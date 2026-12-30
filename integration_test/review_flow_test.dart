import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:quitvaping/main.dart' as app;

// Fixed 2026-12-30: the app builds its buttons from package:material_ui,
// so find.byType(FilledButton) from flutter/material matched nothing and
// the first tap threw "Bad state: No element". Tap by visible text and
// tooltip instead, which is also what a reviewer sees.
Future<void> settle(WidgetTester t, [int seconds = 3]) async {
  await t.runAsync(() => Future<void>.delayed(Duration(seconds: seconds)));
  await t.pump();
}

Future<bool> waitForText(WidgetTester t, String text,
    {int seconds = 30}) async {
  for (var i = 0; i < seconds; i++) {
    await settle(t, 1);
    if (find.text(text).evaluate().isNotEmpty) return true;
  }
  return false;
}

void dumpTexts(String tag) {
  final texts = find
      .byType(Text)
      .evaluate()
      .map((e) => (e.widget as Text).data ?? '')
      .where((s) => s.isNotEmpty)
      .toList();
  debugPrint('$tag|${texts.join(' | ')}');
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('review flow: onboarding to paywall', (t) async {
    app.main();
    // Splash is 1.8s minimum; wait for onboarding welcome.
    final onOnboarding = await waitForText(t, 'Next', seconds: 40);
    dumpTexts('LAUNCH_TEXTS');
    expect(onOnboarding, isTrue, reason: 'onboarding Next never appeared');
    await binding.takeScreenshot('01-launch');
    // 5 onboarding steps: Next x4 then Start my journey.
    for (var i = 0; i < 4; i++) {
      await settle(t, 2);
      await t.tap(find.text('Next').last);
      await settle(t, 2);
      await binding.takeScreenshot('02-step$i');
    }
    await settle(t, 2);
    await t.tap(find.text('Start my journey').last);
    // Paywall opens after onboarding when billing is live; give
    // StoreKit/RevenueCat time to load real prices.
    await settle(t, 12);
    await binding.takeScreenshot('03-paywall');
    dumpTexts('PAYWALL_TEXTS');
    // Scroll paywall to show all plans + restore/terms.
    final scrollable = find.byType(Scrollable);
    if (scrollable.evaluate().isNotEmpty) {
      await t.drag(scrollable.first, const Offset(0, -500));
      await settle(t, 2);
      await binding.takeScreenshot('04-paywall-scroll');
      dumpTexts('PAYWALL_SCROLL_TEXTS');
    }
    // Close paywall -> welcome offer, close again -> home.
    await t.tap(find.byTooltip('Close').first);
    await settle(t, 6);
    await binding.takeScreenshot('05-welcome');
    dumpTexts('WELCOME_TEXTS');
    final close2 = find.byTooltip('Close');
    if (close2.evaluate().isNotEmpty) {
      await t.tap(close2.first);
      await settle(t, 4);
    }
    await binding.takeScreenshot('06-home');
    dumpTexts('HOME_TEXTS');
  }, timeout: const Timeout(Duration(minutes: 10)));
}
