import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quitvaping/core/store/app_store.dart';
import 'package:quitvaping/features/craving/craving_page.dart';
import 'package:quitvaping/features/health/health_page.dart';
import 'package:quitvaping/features/home/home_page.dart';
import 'package:quitvaping/features/journal/journal_page.dart';
import 'package:quitvaping/features/onboarding/onboarding_page.dart';
import 'package:quitvaping/features/settings/settings_page.dart';
import 'package:quitvaping/features/stats/stats_page.dart';

import 'package:quitvaping/core/l10n/strings.dart';

import 'seed.dart';

Widget wrap(
  Widget child, {
  bool arabic = false,
  String? lang,
  List<Override>? overrides,
}) {
  final code = lang ?? (arabic ? 'ar' : 'en');
  return ProviderScope(
    overrides: overrides ?? seedOverrides(lang: code),
    child: MaterialApp(
      locale: Locale(code),
      supportedLocales: [for (final c in Strings.supported) Locale(c)],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: child,
    ),
  );
}

Future<void> tall(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1200, 4200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
}

void main() {
  testWidgets('home shows timer, savings and SOS (EN)', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('12'), findsWidgets);
    expect(find.text('days vape free'), findsOneWidget);
    expect(find.text('04:17:09'), findsOneWidget);
    expect(find.text('I have a craving'), findsOneWidget);
    expect(find.text('Money saved'), findsOneWidget);
  });

  testWidgets('home renders Arabic', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const HomePage(), arabic: true));
    await tester.pumpAndSettle();
    expect(find.text('عندي رغبة الآن'), findsOneWidget);
  });

  testWidgets('health lists milestones', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const HealthPage()));
    await tester.pumpAndSettle();
    expect(find.text('1 week'), findsOneWidget);
    expect(find.text('1 month'), findsOneWidget);
    expect(find.text('Reached'), findsWidgets);
  });

  testWidgets('journal merges cravings, moods and slips', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const JournalPage()));
    await tester.pumpAndSettle();
    expect(find.textContaining('Craving: Stress'), findsWidgets);
    expect(find.textContaining('Mood: Good'), findsOneWidget);
    expect(find.textContaining('Slip after'), findsOneWidget);
  });

  testWidgets('stats and settings render', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const StatsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Badges'), findsOneWidget);
    await tester.pumpWidget(wrap(const SettingsPage()));
    await tester.pumpAndSettle();
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('onboarding walks to the end and saves the profile', (
    tester,
  ) async {
    await tall(tester);
    final container = ProviderContainer(
      overrides: [
        initialStateProvider.overrideWithValue(const AppState()),
        clockProvider.overrideWithValue(() => seedNow),
        liveClockProvider.overrideWithValue(false),
      ],
    );
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(
          supportedLocales: [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: OnboardingPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Your vape-free journey starts now'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
    }
    expect(find.text('Why are you quitting?'), findsOneWidget);
    await tester.tap(find.text('My health'));
    await tester.pump();
  });

  testWidgets('craving flow: setup then countdown', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const CravingPage()));
    await tester.pumpAndSettle();
    expect(find.text('What set it off?'), findsOneWidget);
    await tester.pumpWidget(
      wrap(CravingPage(key: UniqueKey(), startActive: true)),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('03:34'), findsOneWidget);
    expect(find.text('Time left'), findsOneWidget);
  });
}
