import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'purchase_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>(
  (ref) => RevenueCatService(),
);

/// Last known entitlements from the previous run, loaded before the app
/// starts, so a paying user never sees ads while the store is still loading.
bool proCachedAtLaunch = false;
bool noAdsCachedAtLaunch = false;

Future<void> loadEntitlementCache() async {
  final p = await SharedPreferences.getInstance();
  proCachedAtLaunch = p.getBool('ent_pro') ?? false;
  noAdsCachedAtLaunch = p.getBool('ent_noads') ?? false;
}

Future<void> _saveEntitlement(String key, bool v) async {
  final p = await SharedPreferences.getInstance();
  await p.setBool(key, v);
}

/// True while the user has an active Pro entitlement.
class ProController extends Notifier<bool> {
  @override
  bool build() => proCachedAtLaunch;
  void set(bool pro) {
    state = pro;
    _saveEntitlement('ent_pro', pro);
  }
}

final proProvider = NotifierProvider<ProController, bool>(ProController.new);

/// True while the ads-only remove_ads purchase is active. Pro features stay
/// locked; only the banner is hidden.
class NoAdsController extends Notifier<bool> {
  @override
  bool build() => noAdsCachedAtLaunch;
  void set(bool v) {
    state = v;
    _saveEntitlement('ent_noads', v);
  }
}

final noAdsProvider = NotifierProvider<NoAdsController, bool>(
  NoAdsController.new,
);

/// Pro features are locked only when billing is configured and the user is
/// not Pro. Without store keys (debug, tests) nothing is locked.
final lockedProvider = Provider<bool>(
  (ref) =>
      ref.watch(purchaseServiceProvider).configured && !ref.watch(proProvider),
);

/// Plans for the main paywall (`false`) or the one-time welcome offer (`true`).
final plansProvider = FutureProvider.family<List<Plan>, bool>((ref, welcome) {
  return ref
      .read(purchaseServiceProvider)
      .plans(offeringId: welcome ? welcomeOfferingId : null);
});
