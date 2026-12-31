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

/// Exact store product ids, shipped in the binary and used as a direct
/// StoreKit/Play fallback when an offering fetch returns nothing. Apple
/// Guideline 2.1(b) (2026-12-30) said these products "could not be found in
/// the submitted binary" when they only arrived via the offering fetch.
const proWeeklyProductId = 'com.roidnet.quitvaping.pro_weekly';
const proMonthlyProductId = 'com.roidnet.quitvaping.pro_monthly';
const proYearlyProductId = 'com.roidnet.quitvaping.pro_yearly';
const proYearlyWelcomeProductId = 'com.roidnet.quitvaping.pro_yearly_welcome';
const proLifetimeProductId = 'com.roidnet.quitvaping.pro_lifetime';
const proYearlyWelcomePlayProductId = 'com.roidnet.quitvaping.pro_yr_welcome';
const allProductIds = <String>[
  proWeeklyProductId,
  proMonthlyProductId,
  proYearlyProductId,
  proYearlyWelcomeProductId,
  proYearlyWelcomePlayProductId,
  proLifetimeProductId,
  removeAdsProductId,
];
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
  Future<List<Plan>> plans({String? offeringId}) async {
    await _ensureStarted();
    if (!_started) return const [];
    final welcome = offeringId == welcomeOfferingId;
    // One offering attempt only, then the direct StoreKit/Play fallback:
    // a reviewer must see prices fast, never wait through retry loops.
    try {
      final plans = _forTest
          ? await _testOfferings!(offeringId).timeout(
              const Duration(seconds: 10),
            )
          : await _offeringPlans(offeringId).timeout(
              const Duration(seconds: 10),
            );
      if (plans.isNotEmpty) return plans;
    } catch (e) {
      debugPrint('Offerings fetch failed, trying direct products: $e');
    }
    try {
      return _forTest
          ? await _testProducts!(welcome).timeout(
              const Duration(seconds: 10),
            )
          : await _directPlans(welcome).timeout(
              const Duration(seconds: 10),
            );
    } catch (e) {
      debugPrint('Direct product fetch failed: $e');
      return const [];
    }
  }

  Future<List<Plan>> _offeringPlans(String? offeringId) async {
    final all = await Purchases.getOfferings();
    final offering = offeringId == null ? all.current : all.all[offeringId];
    return <Plan>[
      if (offering != null)
        for (final pkg in offering.availablePackages)
          if (_kind(pkg) case final kind?)
            _planOf(pkg.storeProduct, kind, pkg),
    ];
  }

  Future<List<Plan>> _directPlans(bool welcome) async {
    final ids = welcome
        ? const [proYearlyWelcomeProductId, proYearlyWelcomePlayProductId]
        : allProductIds;
    final products = await Purchases.getProducts(ids);
    final seen = <PlanKind>{};
    return [
      for (final p in products)
        if (_kindOfProductId(p.identifier) case final kind?)
          if (welcome ||
              kind != PlanKind.yearly ||
              p.identifier == proYearlyProductId)
            if (seen.add(kind)) _planOf(p, kind, p),
    ];
  }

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
          : (androidKey ?? _envAndroid),
      _testConfigure = null,
      _testCustomerInfo = null,
      _testOfferings = null,
      _testProducts = null,
      _testRestore = null;

  /// Test seam for the poison-init regression (Apple rejection 3): fakes the
  /// SDK boundary so a getCustomerInfo failure after a successful configure
  /// can be simulated without StoreKit.
  @visibleForTesting
  RevenueCatService.forTest({
    required Future<void> Function() configure,
    required Future<void> Function() customerInfo,
    required Future<List<Plan>> Function(String? offeringId) offerings,
    required Future<List<Plan>> Function(bool welcome) products,
    required Future<bool> Function() restore,
  }) : _key = 'test',
       _testConfigure = configure,
       _testCustomerInfo = customerInfo,
       _testOfferings = offerings,
       _testProducts = products,
       _testRestore = restore;

  final Future<void> Function()? _testConfigure;
  final Future<void> Function()? _testCustomerInfo;
  final Future<List<Plan>> Function(String? offeringId)? _testOfferings;
  final Future<List<Plan>> Function(bool welcome)? _testProducts;
  final Future<bool> Function()? _testRestore;
  bool get _forTest => _testConfigure != null;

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
  Future<void>? _initFuture;
  void Function(bool)? _onPro;
  void Function(bool)? _onNoAds;

  @override
  bool get configured =>
      _forTest ||
      (_key.isNotEmpty &&
          !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.android ||
              defaultTargetPlatform == TargetPlatform.iOS));

  bool _isPro(CustomerInfo info) =>
      info.entitlements.active.containsKey(proEntitlement);

  bool _hasNoAds(CustomerInfo info) =>
      info.entitlements.active.containsKey(removeAdsEntitlement) ||
      info.allPurchasedProductIdentifiers.contains(removeAdsProductId);

  @override
  Future<void> init(
    void Function(bool pro) onPro, {
    void Function(bool noAds)? onNoAds,
  }) {
    _onPro = onPro;
    _onNoAds = onNoAds;
    return _ensureStarted();
  }

  /// Starts the SDK once; concurrent callers share the same future, and a
  /// failed start can be retried by the next paywall open. The paywall must
  /// never read plans before this completes (that race returned an empty
  /// plan list that stayed cached for the reviewer).
  Future<void> _ensureStarted() {
    if (!configured) {
      _onPro?.call(false);
      _onNoAds?.call(false);
      return Future.value();
    }
    if (_started) return Future.value();
    return _initFuture ??= () async {
      try {
        if (_forTest) {
          await _testConfigure!().timeout(const Duration(seconds: 20));
        } else {
          await Purchases.configure(PurchasesConfiguration(_key))
              .timeout(const Duration(seconds: 20));
        }
      } catch (e) {
        // Only a configure failure may be retried by the next caller.
        debugPrint('Purchases configure failed: $e');
        _initFuture = null;
        _onPro?.call(false);
        _onNoAds?.call(false);
        return;
      }
      // Configured. From here nothing may unset _started: a slow or failed
      // getCustomerInfo must never poison plans()/restore() (Apple
      // rejection 3: empty paywall, dead Restore, dead Close).
      _started = true;
      void apply(CustomerInfo i) {
        _onPro?.call(_isPro(i));
        _onNoAds?.call(_hasNoAds(i));
      }

      try {
        if (_forTest) {
          await _testCustomerInfo!().timeout(const Duration(seconds: 15));
        } else {
          Purchases.addCustomerInfoUpdateListener(apply);
          apply(
            await Purchases.getCustomerInfo().timeout(
              const Duration(seconds: 15),
            ),
          );
        }
      } catch (e) {
        // Entitlements still arrive via the update listener; plans and
        // restore proceed regardless.
        debugPrint('getCustomerInfo failed (SDK stays configured): $e');
      }
    }();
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

  Plan _planOf(StoreProduct p, PlanKind kind, Object raw) => Plan(
        kind: kind,
        id: p.identifier,
        price: p.price,
        priceString: p.priceString,
        currency: p.currencyCode,
        trialDays: _trialDays(p),
        introPrice: _paidIntro(p)?.price,
        introPriceString: _paidIntro(p)?.priceString,
        raw: raw,
      );

  PlanKind? _kindOfProductId(String id) => switch (id) {
        proWeeklyProductId => PlanKind.weekly,
        proMonthlyProductId => PlanKind.monthly,
        proYearlyProductId ||
        proYearlyWelcomeProductId ||
        proYearlyWelcomePlayProductId =>
          PlanKind.yearly,
        proLifetimeProductId => PlanKind.lifetime,
        removeAdsProductId => PlanKind.removeAds,
        _ => null,
      };

  @override
  Future<List<Plan>> plans({String? offeringId}) async {
    await _ensureStarted();
    if (!_started) return const [];
    final welcome = offeringId == welcomeOfferingId;
    for (var attempt = 0; attempt < 3; attempt++) {
      try {
        final all = await Purchases.getOfferings()
            .timeout(const Duration(seconds: 20));
        final offering = offeringId == null ? all.current : all.all[offeringId];
        final plans = <Plan>[
          if (offering != null)
            for (final pkg in offering.availablePackages)
              if (_kind(pkg) case final kind?)
                _planOf(pkg.storeProduct, kind, pkg),
        ];
        if (plans.isNotEmpty) return plans;
      } catch (e) {
        debugPrint('Offerings attempt $attempt failed: $e');
      }
      if (attempt < 2) {
        await Future<void>.delayed(Duration(seconds: 2 * (attempt + 1)));
      }
    }
    try {
      final ids = welcome
          ? const [proYearlyWelcomeProductId, proYearlyWelcomePlayProductId]
          : allProductIds;
      final products = await Purchases.getProducts(ids)
          .timeout(const Duration(seconds: 20));
      final seen = <PlanKind>{};
      return [
        for (final p in products)
          if (_kindOfProductId(p.identifier) case final kind?)
            if (welcome ||
                kind != PlanKind.yearly ||
                p.identifier == proYearlyProductId)
              if (seen.add(kind)) _planOf(p, kind, p),
      ];
    } catch (e) {
      debugPrint('Direct product fetch failed: $e');
      return const [];
    }
  }

  @override
  Future<PurchaseOutcome> buy(Plan plan) async {
    await _ensureStarted();
    final pkg = plan.raw;
    if (pkg is! Package && pkg is! StoreProduct) {
      return PurchaseOutcome.failed;
    }
    try {
      final r = await Purchases.purchase(
        pkg is Package
            ? PurchaseParams.package(pkg)
            : PurchaseParams.storeProduct(pkg as StoreProduct),
      );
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
    await _ensureStarted();
    if (!_started) return false;
    try {
      if (_forTest) return await _testRestore!();
      final info = await Purchases.restorePurchases().timeout(
        const Duration(seconds: 30),
      );
      return _isPro(info) || _hasNoAds(info);
    } catch (e) {
      debugPrint('Restore failed: $e');
      return false;
    }
  }
}
