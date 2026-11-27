import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quitvaping/core/theme/app_theme.dart';
import 'package:quitvaping/features/craving/craving_page.dart';
import 'package:quitvaping/features/health/health_page.dart';
import 'package:quitvaping/features/home/home_page.dart';
import 'package:quitvaping/features/journal/journal_page.dart';
import 'package:quitvaping/features/onboarding/profile_editor_page.dart';
import 'package:quitvaping/features/stats/stats_page.dart';
import 'package:quitvaping/features/support/support_page.dart';
import 'package:quitvaping/features/settings/settings_page.dart';

import 'seed.dart';

/// Generates store-ready in-app screenshots (golden PNGs) for both locales.
/// Only runs when GENERATE_SCREENSHOTS=1 (screenshots workflow); skipped in CI.
///
/// Run locally:
///   GENERATE_SCREENSHOTS=1 flutter test test/screenshots_test.dart --update-goldens
void main() {
  if (Platform.environment['GENERATE_SCREENSHOTS'] != '1') {
    test('screenshots skipped (set GENERATE_SCREENSHOTS=1)', () {});
    return;
  }

  setUpAll(() async {
    // Real fonts so goldens show actual typography (incl. Arabic).
    for (final f in [
      'Almarai-Regular.ttf',
      'Almarai-Bold.ttf',
      'Almarai-ExtraBold.ttf',
      'Almarai-Light.ttf',
    ]) {
      final data = File('assets/fonts/almarai/$f').readAsBytesSync();
      final loader = FontLoader('Almarai')
        ..addFont(Future.value(ByteData.view(data.buffer)));
      await loader.load();
    }
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      final icons = File(
              '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf')
          .readAsBytesSync();
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.buffer)));
      await loader.load();
    }
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget page, {
    required bool arabic,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: seedOverrides(arabic: arabic),
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(arabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: appTheme(Brightness.light, AppColors.seed, arabic: arabic),
          home: page,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    if (name == 'home_goal') {
      await tester.drag(find.byType(ListView).first, const Offset(0, -760));
      await tester.pumpAndSettle();
    }
    await expectLater(find.byType(MaterialApp),
        matchesGoldenFile('goldens/${name}_${arabic ? 'ar' : 'en'}.png'));
  }

  group('screenshots', () {
    for (final arabic in [false, true]) {
      final l = arabic ? 'AR' : 'EN';
      testWidgets('home $l', (t) => shot(t, 'home', const HomePage(), arabic: arabic));
      testWidgets('craving $l',
          (t) => shot(t, 'craving', const CravingPage(startActive: true), arabic: arabic));
      testWidgets('health $l', (t) => shot(t, 'health', const HealthPage(), arabic: arabic));
      testWidgets('stats $l', (t) => shot(t, 'stats', const StatsPage(), arabic: arabic));
      testWidgets('home_goal $l', (t) => shot(t, 'home_goal', const HomePage(), arabic: arabic));
      testWidgets('support $l', (t) => shot(t, 'support', const SupportPage(), arabic: arabic));
      testWidgets('settings $l', (t) => shot(t, 'settings', const SettingsPage(), arabic: arabic));
      testWidgets('journal $l', (t) => shot(t, 'journal', const JournalPage(), arabic: arabic));
      testWidgets('onboarding $l',
          (t) => shot(t, 'onboarding', const ProfileEditorPage(), arabic: arabic));
    }
  });
}
