import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'purchase_service.dart';

final purchaseServiceProvider = Provider<PurchaseService>(
  (ref) => RevenueCatService(),
);

/// True while the user has an active Pro entitlement.
class ProController extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool pro) => state = pro;
}

final proProvider = NotifierProvider<ProController, bool>(ProController.new);

/// True while the ads-only remove_ads purchase is active. Pro features stay
/// locked; only the banner is hidden.
class NoAdsController extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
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
