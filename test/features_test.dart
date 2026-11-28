import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/models/models.dart';
import 'package:quitvaping/core/store/app_store.dart';
import 'package:quitvaping/features/home/home_page.dart';
import 'package:quitvaping/features/settings/settings_page.dart';
import 'package:quitvaping/features/stats/stats_page.dart';
import 'package:quitvaping/features/support/support_page.dart';

import 'seed.dart';
import 'widget_test.dart' show wrap, tall;

void main() {
  test('profile keeps goal and buddy through JSON', () {
    const p = Profile(
      goalName: 'Trip',
      goalAmount: 150,
      buddyName: 'Sam',
      buddyPhone: '123',
    );
    final q = Profile.fromJson(p.toJson());
    expect(q.goalName, 'Trip');
    expect(q.goalAmount, 150);
    expect(q.buddyPhone, '123');
  });

  test('reminder settings survive JSON and default to off', () {
    expect(const AppState().reminderOn, false);
    final s = AppState.fromJson(
      const AppState(reminderOn: true, reminderMinutes: 480).toJson(),
    );
    expect(s.reminderOn, true);
    expect(s.reminderMinutes, 480);
  });

  testWidgets('home shows goal progress and share (EN)', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('Weekend away'), findsOneWidget);
    expect(find.text('Share my progress'), findsOneWidget);
  });

  testWidgets('support page lists quit lines and buddy (EN)', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const SupportPage()));
    await tester.pumpAndSettle();
    expect(find.textContaining('1-800-QUIT-NOW'), findsOneWidget);
    expect(find.text('Call Sam'), findsOneWidget);
  });

  testWidgets('settings has the reminder switch (AR)', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const SettingsPage(), arabic: true));
    await tester.pumpAndSettle();
    expect(find.text('تذكير يومي'), findsOneWidget);
  });

  testWidgets('home uses Arabic plural for 11+ days (AR)', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const HomePage(), arabic: true));
    await tester.pumpAndSettle();
    // Seed user is 12 days in: singular with tanwin, not the bare plural.
    expect(find.text('يومًا بلا تدخين إلكتروني'), findsOneWidget);
  });

  testWidgets('stats shows a zero best streak for a fresh user', (tester) async {
    await tall(tester);
    await tester.pumpWidget(
      wrap(
        const StatsPage(),
        overrides: [
          initialStateProvider.overrideWithValue(
            AppState(
              onboardingDone: true,
              profile: Profile(quitAtMs: seedNow.millisecondsSinceEpoch),
            ),
          ),
          clockProvider.overrideWithValue(() => seedNow),
          liveClockProvider.overrideWithValue(false),
        ],
      ),
    );
    await tester.pumpAndSettle();
    // A zero streak must not render as "1m" from the duration formatter.
    expect(find.text('0'), findsWidgets);
    expect(find.text('1m'), findsNothing);
  });
}
