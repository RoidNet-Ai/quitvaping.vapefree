import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quitvaping/core/l10n/strings.dart';
import 'package:quitvaping/core/theme/app_theme.dart';
import 'package:quitvaping/features/craving/craving_page.dart';
import 'package:quitvaping/features/health/health_page.dart';
import 'package:quitvaping/features/home/home_page.dart';
import 'package:quitvaping/features/journal/journal_page.dart';
import 'package:quitvaping/features/onboarding/profile_editor_page.dart';
import 'package:quitvaping/features/stats/stats_page.dart';
import 'package:quitvaping/features/support/support_page.dart';
import 'package:quitvaping/features/settings/settings_page.dart';

import 'package:quitvaping/core/purchases/pro.dart';
import 'package:quitvaping/features/paywall/paywall_page.dart';

import 'paywall_test.dart' show FakePurchaseService;

import 'package:quitvaping/features/card/progress_card_page.dart';
import 'package:quitvaping/features/learn/learn_page.dart';
import 'package:quitvaping/features/taper/taper_page.dart';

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
    TestWidgetsFlutterBinding.ensureInitialized();
    // Version line on the Settings page reads package info.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/package_info'),
          (call) async => <String, dynamic>{
            'appName': 'Quit Vaping',
            'packageName': 'com.roidnet.quitvaping.vapefree',
            'version': '1.0.0',
            'buildNumber': '1',
          },
        );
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
    final noto = FontLoader('NotoSans');
    for (final f in ['NotoSans-Regular.ttf', 'NotoSans-Bold.ttf']) {
      final data = File('assets/fonts/noto/$f').readAsBytesSync();
      noto.addFont(Future.value(ByteData.view(data.buffer)));
    }
    await noto.load();
    for (final entry in {
      'Poppins': ['Regular', 'Medium', 'SemiBold', 'Bold'],
      'Manrope': ['Regular', 'Medium', 'Bold'],
    }.entries) {
      final loader = FontLoader(entry.key);
      for (final w in entry.value) {
        final data = File(
          'assets/fonts/${entry.key.toLowerCase()}/${entry.key}-$w.ttf',
        ).readAsBytesSync();
        loader.addFont(Future.value(ByteData.view(data.buffer)));
      }
      await loader.load();
    }
    final flutterRoot = Platform.environment['FLUTTER_ROOT'];
    if (flutterRoot != null) {
      final icons = File(
        '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ).readAsBytesSync();
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.view(icons.buffer)));
      await loader.load();
    }
  });

  Future<void> shot(
    WidgetTester tester,
    String name,
    Widget page, {
    required String lang,
    bool dark = false,
    bool billing = false,
    double? scroll,
  }) async {
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...seedOverrides(lang: lang),
          if (billing)
            purchaseServiceProvider.overrideWithValue(FakePurchaseService()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: Locale(lang),
          supportedLocales: [for (final c in Strings.supported) Locale(c)],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          // Headless captures paint elevation shadows as solid black rings;
          // flatten FAB elevation for the store shots only.
          theme: appTheme(
            dark ? Brightness.dark : Brightness.light,
            AppColors.seed,
            arabic: lang == 'ar',
          ).copyWith(
            floatingActionButtonTheme: const FloatingActionButtonThemeData(
              elevation: 0,
              focusElevation: 0,
              hoverElevation: 0,
              highlightElevation: 0,
            ),
          ),
          home: page,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    FocusManager.instance.primaryFocus?.unfocus();
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await tester.pump(const Duration(milliseconds: 100));
    if (name == 'stats' && lang == 'de') {
      // German splits "Widerstaende / n" inside the summary cards, and the
      // chart plus every badge row is taller than the frame. Open the frame on
      // the chart card's top edge, then nudge it so the bottom edge lands on a
      // badge row's bottom instead of cutting a card in half.
      // The list's own height, not the screen's: the app bar takes the top.
      final listFinder = find.byType(ListView).first;
      final vh = tester.getRect(listFinder).height;
      final list = find
          .descendant(of: listFinder, matching: find.byType(Scrollable))
          .first;
      final pos = tester.state<ScrollableState>(list).position;
      final viewTop = tester.getRect(listFinder).top;
      pos.jumpTo(0);
      await tester.pumpAndSettle();
      // the chart card is the fourth card: three summary tiles come first
      final cards = find.byType(Card);
      final chartTop = tester.getRect(cards.at(3)).top - viewTop;
      var summaryBottom = 0.0;
      for (var i = 0; i < 3 && i < cards.evaluate().length; i++) {
        final b = tester.getRect(cards.at(i)).bottom - viewTop;
        if (b > summaryBottom) summaryBottom = b;
      }
      pos.jumpTo(chartTop);
      await tester.pumpAndSettle();
      // Card edges in list coordinates, measured where the badge rows are on
      // screen so they are built.
      final tops = <double>[];
      final bottoms = <double>[];
      for (var i = 0; i < cards.evaluate().length; i++) {
        final r = tester.getRect(cards.at(i));
        tops.add(r.top - viewTop + pos.pixels);
        bottoms.add(r.bottom - viewTop + pos.pixels);
      }
      bool cutsCard(double y) => [
        for (var i = 0; i < tops.length; i++)
          if (y > tops[i] + 2 && y < bottoms[i] - 2) i,
      ].isNotEmpty;
      final edge = chartTop + vh;
      final candidates = <double>[
        for (final b in bottoms) b - vh,
      ]..sort();
      // No scroll keeps the chart card whole and closes on a card bottom: the
      // card bottoms sit 126 apart and the frame is 844. So close the bottom
      // in the gap below a badge row and let the top show a few pixels of the
      // summary cards' padding, which carries no text.
      var target = chartTop;
      for (final c in candidates) {
        if (c < summaryBottom + 2) continue;
        if (c > chartTop + 60) break;
        if (!cutsCard(c) && !cutsCard(c + vh)) {
          target = c;
          break;
        }
      }
      debugPrint('stats $lang: chartTop $chartTop summaryBottom $summaryBottom '
          'edge $edge candidates ${candidates.map((c) => c.toStringAsFixed(1)).join(",")} '
          'target $target');
      pos.jumpTo(target);
      await tester.pumpAndSettle();
    }
    if (name == 'learn' || name == 'journal' || (name == 'stats' && lang != 'de')) {
      // These pages are taller than the frame, so the last row used to be
      // sliced by the bottom edge. Scroll forward by the distance that puts the
      // bottom of the first row that crosses the edge exactly on it: that row
      // is whole and the next one starts below the frame, in every language.
      final vh = tester.view.physicalSize.height / tester.view.devicePixelRatio;
      final rows =
          name == 'learn' ? find.byType(ListTile) : find.byType(Card);
      var dy = 0.0;
      for (var i = 0; i < rows.evaluate().length; i++) {
        final bottom = tester.getRect(rows.at(i)).bottom;
        if (bottom > vh) {
          dy = bottom - vh;
          break;
        }
      }
      final list = find
          .descendant(
            of: find.byType(ListView).first,
            matching: find.byType(Scrollable),
          )
          .first;
      final pos = tester.state<ScrollableState>(list).position;
      debugPrint('$name $lang: dy $dy, pixels ${pos.pixels}');
      pos.jumpTo(pos.pixels + dy);
      await tester.pumpAndSettle();
    }
    if (scroll != null) {
      await tester.drag(find.byType(ListView).first, Offset(0, -scroll));
      await tester.pumpAndSettle();
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/${name}_$lang.png'),
    );
  }

  group('screenshots', () {
    for (final lang in Strings.supported) {
      final l = lang.toUpperCase();
      testWidgets(
        'home $l',
        (t) => shot(t, 'home', const HomePage(), lang: lang),
      );
      testWidgets(
        'craving $l',
        (t) => shot(
          t,
          'craving',
          const CravingPage(startActive: true),
          lang: lang,
        ),
      );
      testWidgets(
        'health $l',
        (t) => shot(t, 'health', const HealthPage(), lang: lang),
      );
      testWidgets(
        'stats $l',
        // German splits "Widerstaende / n" inside the summary cards, so the
        // German stats capture starts below them and shows chart + triggers.
        (t) => shot(
          t,
          'stats',
          const StatsPage(),
          lang: lang,
        ),
      );
      testWidgets(
        'home_goal $l',
        (t) => shot(t, 'home_goal', const HomePage(), lang: lang, scroll: 760),
      );
      testWidgets(
        'home_dark $l',
        (t) => shot(t, 'home_dark', const HomePage(), lang: lang, dark: true),
      );
      testWidgets(
        'support $l',
        (t) => shot(t, 'support', const SupportPage(), lang: lang),
      );
      testWidgets(
        'settings $l',
        (t) => shot(t, 'settings', const SettingsPage(), lang: lang),
      );
      testWidgets(
        'journal $l',
        (t) => shot(t, 'journal', const JournalPage(), lang: lang),
      );
      testWidgets(
        'paywall $l',
        (t) => shot(
          t,
          'paywall',
          const PaywallPage(trigger: 'ob'),
          lang: lang,
          billing: true,
        ),
      );
      testWidgets(
        'card $l',
        (t) => shot(t, 'card', const ProgressCardPage(), lang: lang),
      );
      testWidgets(
        'learn $l',
        (t) => shot(t, 'learn', const LearnPage(), lang: lang),
      );
      testWidgets(
        'taper $l',
        (t) => shot(t, 'taper', const TaperPage(), lang: lang),
      );
      testWidgets(
        'onboarding $l',
        (t) => shot(t, 'onboarding', const ProfileEditorPage(), lang: lang),
      );
    }
  });
}
