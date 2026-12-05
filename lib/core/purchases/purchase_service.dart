import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

/// RevenueCat entitlement that unlocks every Pro feature.
const proEntitlement = 'pro';

/// RevenueCat offering ids. The default offering is the one marked current
/// in the dashboard; the welcome offering holds the one-time reduced plans.
const welcomeOfferingId = 'welcome';

/// RevenueCat entitlement for the one-time remove_ads product only. It turns
/// ads off and unlocks nothing else.
const removeAdsEntitlement = 'remove_ads';
const removeAdsProductId = 'com.roidnet.quitvaping.remove_ads';

/// Store product ids (set up later in the stores and RevenueCat):
/// com.roidnet.quitvaping.pro_weekly / pro_monthly / pro_yearly / pro_lifetime.
enum PlanKind { weekly, monthly, yearly, lifetime, removeAds }

/// One purchasable plan, already priced by the store in the user's currency.
class Plan {
  const Plan({
    required this.kind,
    required this.id,
    required this.price,
    required this.priceString,
    this.currency = 'USD',
    this.trialDays = 0,
    this.introPrice,
    this.introPriceString,
    this.raw,
  });

  final PlanKind kind;
  final String id;
  final double price;
  final String priceString;
  final String currency;

  /// Free-trial length in days, 0 when the plan has no trial.
  final int trialDays;

  /// Paid first-period price (welcome offer: first year at about half price,
  /// renewing at [price]). Null when the plan has no paid intro.
  final double? introPrice;
  final String? introPriceString;

  /// Store object handed back to [PurchaseService.buy].
  final Object? raw;
}

enum PurchaseOutcome { purchased, cancelled, failed }

/// Store billing behind one small interface so the UI and tests never touch
/// the SDK. [configured] is false until API keys are supplied at build time.
abstract class PurchaseService {
  bool get configured;

  /// Starts the SDK. [onPro] is called now and whenever entitlement changes.
  /// [onNoAds] reports the ads-only "remove_ads" entitlement (not Pro).
  Future<void> init(
    void Function(bool pro) onPro, {
    void Function(bool noAds)? onNoAds,
  });

  /// Plans of the current offering, or of [offeringId] when given.
  Future<List<Plan>> plans({String? offeringId});

  Future<PurchaseOutcome> buy(Plan plan);

  /// Returns true when the restore found an active Pro entitlement.
  Future<bool> restore();
}

/// Used when no API key is set, in tests and on unsupported platforms.
/// Nothing is locked while the service is not configured.
class NoopPurchaseService implements PurchaseService {
  const NoopPurchaseService();

  @override
  bool get configured => false;
  @override
  Future<void> init(
    void Function(bool pro) onPro, {
    void Function(bool noAds)? onNoAds,
  }) async {
    onPro(false);
    onNoAds?.call(false);
  }

  @override
  Future<List<Plan>> plans({String? offeringId}) async => const [];
  @override
  Future<PurchaseOutcome> buy(Plan plan) async => PurchaseOutcome.failed;
  @override
  Future<bool> restore() async => false;
}

/// RevenueCat implementation. Keys come from the build:
/// `--dart-define=REVENUECAT_ANDROID_KEY=goog_...` and `REVENUECAT_IOS_KEY=appl_...`.
class RevenueCatService implements PurchaseService {
  RevenueCatService({String? androidKey, String? iosKey})
    : _key = defaultTargetPlatform == TargetPlatform.iOS
          ? (iosKey ?? _envIos)
          : (androidKey ?? _envAndroid);

  // Both define names are accepted: RC_ANDROID_KEY / RC_IOS_KEY (repo secrets)
  // and the older REVENUECAT_ANDROID_KEY / REVENUECAT_IOS_KEY.
  static const String _envAndroid =
      String.fromEnvironment('RC_ANDROID_KEY') != ''
      ? String.fromEnvironment('RC_ANDROID_KEY')
      : String.fromEnvironment('REVENUECAT_ANDROID_KEY');
  static const String _envIos = String.fromEnvironment('RC_IOS_KEY') != ''
      ? String.fromEnvironment('RC_IOS_KEY')
      : String.fromEnvironment('REVENUECAT_IOS_KEY');

  final String _key;
  bool _started = false;

  @override
  bool get configured =>
      _key.isNotEmpty &&
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool _isPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(proEntitlement);

  bool _hasNoAds(CustomerInfo info) =>
      info.entitlements.active.containsKey(removeAdsEntitlement) ||
      info.allPurchasedProductIdentifiers.contains(removeAdsProductId);

  @override
  Future<void> init(
    void Function(bool pro) onPro, {
    void Function(bool noAds)? onNoAds,
  }) async {
    if (!configured || _started) {
      onPro(false);
      onNoAds?.call(false);
      return;
    }
    try {
      await Purchases.configure(PurchasesConfiguration(_key));
      _started = true;
      void apply(CustomerInfo i) {
        onPro(_isPro(i));
        onNoAds?.call(_hasNoAds(i));
      }

      Purchases.addCustomerInfoUpdateListener(apply);
      apply(await Purchases.getCustomerInfo());
    } catch (e) {
      debugPrint('Purchases init failed: $e');
      onPro(false);
      onNoAds?.call(false);
    }
  }

  PlanKind? _kind(Package pkg) =>
      pkg.storeProduct.identifier.contains('remove_ads')
      ? PlanKind.removeAds
      : _kindOf(pkg.packageType);

  PlanKind? _kindOf(PackageType t) => switch (t) {
    PackageType.weekly => PlanKind.weekly,
    PackageType.monthly => PlanKind.monthly,
    PackageType.annual => PlanKind.yearly,
    PackageType.lifetime => PlanKind.lifetime,
    _ => null,
  };

  IntroductoryPrice? _paidIntro(StoreProduct p) {
    final i = p.introductoryPrice;
    return i != null && i.price > 0 ? i : null;
  }

  int _trialDays(StoreProduct p) {
    final i = p.introductoryPrice;
    if (i == null || i.price != 0) return 0;
    final n = i.periodNumberOfUnits * i.cycles;
    return switch (i.periodUnit) {
      PeriodUnit.day => n,
      PeriodUnit.week => n * 7,
      PeriodUnit.month => n * 30,
      PeriodUnit.year => n * 365,
      _ => 0,
    };
  }

  @override
  Future<List<Plan>> plans({String? offeringId}) async {
    if (!_started) return const [];
    try {
      final all = await Purchases.getOfferings();
      final offering = offeringId == null ? all.current : all.all[offeringId];
      if (offering == null) return const [];
      return [
        for (final pkg in offering.availablePackages)
          if (_kind(pkg) case final kind?)
            Plan(
              kind: kind,
              id: pkg.storeProduct.identifier,
              price: pkg.storeProduct.price,
              priceString: pkg.storeProduct.priceString,
              currency: pkg.storeProduct.currencyCode,
              trialDays: _trialDays(pkg.storeProduct),
              introPrice: _paidIntro(pkg.storeProduct)?.price,
              introPriceString: _paidIntro(pkg.storeProduct)?.priceString,
              raw: pkg,
            ),
      ];
    } catch (e) {
      debugPrint('Offerings failed: $e');
      return const [];
    }
  }

  @override
  Future<PurchaseOutcome> buy(Plan plan) async {
    final pkg = plan.raw;
    if (pkg is! Package) return PurchaseOutcome.failed;
    try {
      final r = await Purchases.purchase(PurchaseParams.package(pkg));
      final ok = plan.kind == PlanKind.removeAds
          ? _hasNoAds(r.customerInfo)
          : _isPro(r.customerInfo);
      return ok ? PurchaseOutcome.purchased : PurchaseOutcome.failed;
    } catch (e) {
      final code = e is PlatformException
          ? PurchasesErrorHelper.getErrorCode(e)
          : null;
      if (code == PurchasesErrorCode.purchaseCancelledError) {
        return PurchaseOutcome.cancelled;
      }
      debugPrint('Purchase failed: $e');
      return PurchaseOutcome.failed;
    }
  }

  @override
  Future<bool> restore() async {
    if (!_started) return false;
    try {
      final info = await Purchases.restorePurchases();
      return _isPro(info) || _hasNoAds(info);
    } catch (e) {
      debugPrint('Restore failed: $e');
      return false;
    }
  }
}
