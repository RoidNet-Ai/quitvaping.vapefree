import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/purchases/purchase_service.dart';

/// Apple rejection 3 guard: configure succeeds but getCustomerInfo fails
/// or times out. That must never poison the SDK: plans still load (offering
/// first, direct products as fallback) and restore still runs.
void main() {
  const yearly = Plan(
    kind: PlanKind.yearly,
    id: proYearlyProductId,
    price: 19.99,
    priceString: r'$19.99',
  );

  RevenueCatService poisoned({
    required Future<List<Plan>> Function(String?) offerings,
    required Future<List<Plan>> Function(bool) products,
    required Future<bool> Function() restore,
  }) => RevenueCatService.forTest(
    configure: () async {},
    customerInfo: () async => throw Exception('getCustomerInfo timed out'),
    offerings: offerings,
    products: products,
    restore: restore,
  );

  test('getCustomerInfo failure does not block plans from offerings', () async {
    final svc = poisoned(
      offerings: (_) async => const [yearly],
      products: (_) async => const [],
      restore: () async => true,
    );
    await svc.init((_) {});
    final plans = await svc.plans();
    expect(plans.map((p) => p.id), [proYearlyProductId]);
  });

  test('empty offering falls back to direct products after poison', () async {
    var productCalls = 0;
    final svc = poisoned(
      offerings: (_) async => const [],
      products: (_) async {
        productCalls++;
        return const [yearly];
      },
      restore: () async => true,
    );
    final plans = await svc.plans();
    expect(plans, isNotEmpty);
    expect(productCalls, 1);
  });

  test('offering failure falls back to direct products after poison', () async {
    final svc = poisoned(
      offerings: (_) async => throw Exception('offerings down'),
      products: (_) async => const [yearly],
      restore: () async => true,
    );
    expect(await svc.plans(), isNotEmpty);
  });

  test('restore still runs after getCustomerInfo failure', () async {
    var restoreCalls = 0;
    final svc = poisoned(
      offerings: (_) async => const [yearly],
      products: (_) async => const [],
      restore: () async {
        restoreCalls++;
        return true;
      },
    );
    await svc.init((_) {});
    expect(await svc.restore(), isTrue);
    expect(restoreCalls, 1);
  });

  test('restore starts the SDK itself when init never ran', () async {
    var configured = false;
    final svc = RevenueCatService.forTest(
      configure: () async => configured = true,
      customerInfo: () async => throw Exception('timeout'),
      offerings: (_) async => const [yearly],
      products: (_) async => const [],
      restore: () async => true,
    );
    expect(await svc.restore(), isTrue);
    expect(configured, isTrue);
  });
}
