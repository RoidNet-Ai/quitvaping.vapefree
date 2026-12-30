import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quitvaping/main.dart' as app;

Future<void> settle(WidgetTester t, [int seconds = 3]) async {
  await t.runAsync(() => Future<void>.delayed(Duration(seconds: seconds)));
  await t.pump();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('review flow: onboarding to paywall', (t) async {
    app.main();
    await settle(t, 6);
    await binding.takeScreenshot('01-launch');
    // 5 onboarding steps: Next x4 then Start.
    for (var i = 0; i < 5; i++) {
      final btn = find.byType(FilledButton).last;
      await t.tap(btn);
      await settle(t, 2);
      await binding.takeScreenshot('02-step$i');
    }
    // Paywall should be open; give StoreKit/RevenueCat time to load prices.
    await settle(t, 12);
    await binding.takeScreenshot('03-paywall');
    final texts = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data ?? '')
        .where((s) => s.isNotEmpty)
        .toList();
    debugPrint('PAYWALL_TEXTS|${texts.join(' | ')}');
    // Scroll paywall to show all plans + restore/terms.
    await t.drag(find.byType(ListView).first, const Offset(0, -500));
    await settle(t, 2);
    await binding.takeScreenshot('04-paywall-scroll');
    // Close paywall -> welcome offer, close again -> home.
    await t.tap(find.byIcon(Icons.close_rounded).first);
    await settle(t, 6);
    await binding.takeScreenshot('05-welcome');
    await t.tap(find.byIcon(Icons.close_rounded).first);
    await settle(t, 4);
    await binding.takeScreenshot('06-home');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
