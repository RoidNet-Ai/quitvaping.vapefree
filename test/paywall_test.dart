import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/purchases/pro.dart';
import 'package:quitvaping/core/purchases/pro_gate.dart';
import 'package:quitvaping/core/purchases/purchase_service.dart';
import 'package:quitvaping/features/paywall/paywall_page.dart';
import 'package:material_ui/material_ui.dart';

import 'package:quitvaping/core/store/app_store.dart';

import 'seed.dart';
import 'widget_test.dart' show wrap, tall;

/// Billing double: fixed plans, records purchases, never touches the SDK.
class FakePurchaseService implements PurchaseService {
  FakePurchaseService({this.isConfigured = true});
  final bool isConfigured;
  final bought = <PlanKind>[];

  @override
  bool get configured => isConfigured;
  @override
  Future<void> init(
    void Function(bool pro) onPro, {
    void Function(bool noAds)? onNoAds,
  }) async => onPro(false);
  @override
  Future<List<Plan>> plans({String? offeringId}) async => const [
    Plan(kind: PlanKind.weekly, id: 'w', price: 2.99, priceString: r'$2.99'),
    Plan(kind: PlanKind.monthly, id: 'm', price: 7.99, priceString: r'$7.99'),
    Plan(
      kind: PlanKind.yearly,
      id: 'y',
      price: 29.99,
      priceString: r'$29.99',
      trialDays: 3,
    ),
    Plan(
      kind: PlanKind.lifetime,
      id: 'l',
      price: 49.99,
      priceString: r'$49.99',
    ),
  ];
  @override
  Future<PurchaseOutcome> buy(Plan plan) async {
    bought.add(plan.kind);
    return PurchaseOutcome.purchased;
  }

  @override
  Future<bool> restore() async => false;
}

void main() {
  List<Override> overrides(PurchaseService s, {String lang = 'en'}) => [
    ...seedOverrides(lang: lang),
    purchaseServiceProvider.overrideWithValue(s),
  ];

  testWidgets('paywall highlights yearly with trial and reminder line', (
    tester,
  ) async {
    await tall(tester);
    await tester.pumpWidget(
      wrap(
        const PaywallPage(trigger: 'ob'),
        overrides: overrides(FakePurchaseService()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Stay on track with Pro'), findsOneWidget);
    expect(find.text('Most popular'), findsOneWidget);
    expect(find.text('Save 81%'), findsOneWidget); // vs 52 weekly payments
    expect(find.text('Start 3-day free trial'), findsOneWidget);
    expect(find.textContaining('remind you the day before'), findsOneWidget);
    expect(find.byIcon(Icons.close_rounded), findsOneWidget);
  });

  testWidgets('paywall buys the selected plan and works in German', (
    tester,
  ) async {
    await tall(tester);
    final fake = FakePurchaseService();
    await tester.pumpWidget(
      wrap(
        const PaywallPage(trigger: 'day3'),
        lang: 'de',
        overrides: overrides(fake, lang: 'de'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('3 Tage ohne Dampfen. Bleib im Schwung.'), findsOneWidget);
    await tester.tap(find.text('Lebenslang'));
    await tester.pump();
    await tester.tap(find.text('Weiter'));
    await tester.pump();
    expect(fake.bought, [PlanKind.lifetime]);
  });

  testWidgets('gate locks when billing is live and opens when not', (
    tester,
  ) async {
    await tall(tester);
    await tester.pumpWidget(
      wrap(
        const ProGate(child: Text('secret')),
        overrides: overrides(FakePurchaseService()),
      ),
    );
    await tester.pump();
    expect(find.text('secret'), findsNothing);
    expect(find.text('Pro feature'), findsOneWidget);

    await tester.pumpWidget(
      wrap(
        const ProGate(child: Text('secret')),
        overrides: overrides(FakePurchaseService(isConfigured: false)),
      ),
    );
    await tester.pump();
    expect(find.text('secret'), findsOneWidget);
  });

  test('paywall triggers persist through JSON; noop service stays off', () {
    final s = AppState.fromJson(
      const AppState(paywallShown: {'day3': 5}).toJson(),
    );
    expect(s.paywallShown['day3'], 5);
    expect(const NoopPurchaseService().configured, false);
  });
}
