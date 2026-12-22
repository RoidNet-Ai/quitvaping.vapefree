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
    if (name == 'journal' || name == 'learn' || name == 'stats') {
      // All three list screens are taller than the frame, so a frame has to
      // give somewhere. Measure every card, every list row and every line of
      // text top and bottom, then take the first scroll where neither the top
      // nor the bottom edge falls inside one. A list always has a gap within a
      // row or two of the edge, so this costs nothing.
      final listFinder = find.byType(ListView).first;
      final list = find
          .descendant(of: listFinder, matching: find.byType(Scrollable))
          .first;
      final pos = tester.state<ScrollableState>(list).position;
      final viewTop = tester.getRect(listFinder).top;
      final vh = tester.getRect(listFinder).height;
      final rows = <Rect>[];   // card and row boxes, never text
      final rects = <Rect>[];  // everything, text included
      void grabInto(List<Rect> rl, List<Rect> rw, List<Rect> rt) {
        // Only what scrolls with the list: the app bar and the floating button
        // sit still on screen, so their screen position is not a content
        // position and would land a phantom box wherever the list was.
        Rect content(Element e) {
          final r = tester.getRect(find.byElementPredicate((x) => x == e));
          return Rect.fromLTRB(r.left, r.top - viewTop + pos.pixels, r.right,
              r.bottom - viewTop + pos.pixels);
        }

        for (final f in [
          find.descendant(of: listFinder, matching: find.byType(Card)),
          find.descendant(of: listFinder, matching: find.byType(ListTile)),
        ]) {
          for (final e in f.evaluate()) {
            final box = content(e);
            rl.add(box);
            rw.add(box);
          }
        }
        final texts = find.descendant(of: listFinder, matching: find.byType(Text));
        for (final e in texts.evaluate()) {
          final box = content(e);
          rl.add(box);
          rt.add(box);
        }
      }

      void grab() => grabInto(rects, rows, <Rect>[]);

      // The floating button stays put while the list scrolls under it, so a
      // line of text that ends up beneath it reads as a truncated word even
      // when it clears the frame edge. Its rect is in screen coordinates.
      final overlays = <Rect>[
        for (final f in [
          find.byType(FloatingActionButton),
          find.byType(SnackBar),
          find.byType(MaterialBanner),
        ])
          for (final e in f.evaluate())
            tester.getRect(find.byElementPredicate((x) => x == e)),
      ];
      if (name == 'journal') {
        debugPrint('OVL $lang count ${overlays.length} $overlays');
      }
      bool clearOfOverlays(List<Rect> texts, double s) => !texts.any((r) {
            final screen = Rect.fromLTRB(r.left, r.top - s + viewTop, r.right,
                r.bottom - s + viewTop);
            return overlays.any((o) => screen.overlaps(o.inflate(2)));
          });

      bool cleanIn(List<Rect> rs, double y) =>
          !rs.any((r) => y > r.top - 3 && y < r.bottom + 3);

      // every child built once at both ends of the list before measuring
      pos.jumpTo(pos.maxScrollExtent);
      await tester.pumpAndSettle();
      grab();
      pos.jumpTo(0);
      await tester.pumpAndSettle();
      grab();
      // Three pixels of clearance, not zero: an edge that lands exactly on a
      // glyph's bottom still clips it.
      bool clean(double y) =>
          !rects.any((r) => y > r.top - 3 && y < r.bottom + 3);

      var minS = 0.0;
      if (name == 'stats' && lang == 'de') {
        // German splits "Widerstaende / n" inside the summary tiles, so the
        // German stats frame starts below them.
        final cards = find.byType(Card);
        for (var i = 0; i < 3 && i < cards.evaluate().length; i++) {
          final b = tester.getRect(cards.at(i)).bottom - viewTop;
          if (b + 2 > minS) minS = b + 2;
        }
      }
      var topOnly = -1.0;
      var both = -1.0;
      var backup = -1.0;
      // A lazy list only builds the rows near where it is, so a scroll that
      // looked clear from the two ends can still cut a card that was never
      // built. Re-measure at the candidate itself before trusting it.
      for (var s = minS; s <= pos.maxScrollExtent; s += 1) {
        if (!clean(s)) continue;
        if (topOnly < 0) topOnly = s;
        if (!clean(s + vh)) continue;
        pos.jumpTo(s);
        await tester.pumpAndSettle();
        final here = <Rect>[];
        final hereText = <Rect>[];
        grabInto(here, <Rect>[], hereText);
        if (!cleanIn(here, s) || !cleanIn(here, s + vh)) continue;
        if (backup < 0) backup = s;
        if (!clearOfOverlays(hereText, s)) {
          if (name == 'journal' && lang == 'tr' && s > 440 && s < 470) {
            for (final r in hereText) {
              final sc = Rect.fromLTRB(
                  r.left, r.top - s + viewTop, r.right, r.bottom - s + viewTop);
              if (overlays.any((o) => sc.overlaps(o.inflate(2)))) {
                debugPrint('OVL tr s $s text $sc');
              }
            }
          }
          continue;
        }
        both = s;
        break;
      }
      if (both < 0) {
        // Rows with no gap between them (the lessons list) have no clean
        // bottom edge anywhere, so end the frame on a row's own bottom edge
        // instead, which is still a whole row.
        // Among the scrolls whose bottom edge sits on a row's bottom, take the
        // one that leaves the most room between the last line of text and the
        // edge, so the row ends at the frame without any line being clipped.
        var bestClear = -1.0;
        for (var s = minS; s <= pos.maxScrollExtent; s += 1) {
          if (rects.any((r) => s > r.top - 2 && s < r.bottom + 2)) continue;
          final edge = s + vh;
          if (!rows.any((r) => (r.bottom - edge).abs() <= 3)) continue;
          // nothing may straddle the edge: that is a clipped line
          if (rects.any((r) => r.top < edge - 2 && r.bottom > edge + 2)) {
            continue;
          }
          var clear = 9999.0;
          for (final r in rects) {
            if (r.bottom <= edge && edge - r.bottom < clear) {
              clear = edge - r.bottom;
            }
          }
          if (clear > bestClear) {
            bestClear = clear;
            both = s;
          }
        }
      }
      if (both < 0) {
        var rowHits = 0, straddles = 0;
        for (var s = minS; s <= pos.maxScrollExtent; s += 1) {
          final edge = s + vh;
          if (!rows.any((r) => (r.bottom - edge).abs() <= 3)) continue;
          rowHits++;
          if (rects.any((r) => r.top < edge - 2 && r.bottom > edge + 2)) {
            straddles++;
          }
        }
        debugPrint('$name $lang fallback: rowHits $rowHits straddles $straddles');
      }
      // A row that ends on the frame can still run under the floating button.
      // Where it does, take the next row boundary whose text clears it.
      if (both >= 0) {
        pos.jumpTo(both);
        await tester.pumpAndSettle();
        final t = <Rect>[];
        grabInto(<Rect>[], <Rect>[], t);
        if (!clearOfOverlays(t, both)) {
          var tried = 0;
          var found = -1.0;
          for (var s = minS; s <= pos.maxScrollExtent && tried < 40; s += 1) {
            final edge = s + vh;
            if (!rows.any((r) => (r.bottom - edge).abs() <= 3)) continue;
            tried++;
            pos.jumpTo(s);
            await tester.pumpAndSettle();
            final rs = <Rect>[];
            final tx = <Rect>[];
            grabInto(rs, <Rect>[], tx);
            if (!cleanIn(rs, s)) continue;
            if (!clearOfOverlays(tx, s)) continue;
            found = s;
            break;
          }
          if (found >= 0) {
            both = found;
          } else if (backup >= 0) {
            both = backup;
          }
        }
      }
      final target = both >= 0 ? both : (topOnly >= 0 ? topOnly : minS);
      debugPrint('$name $lang: minS $minS both $both topOnly $topOnly '
          'target $target max ${pos.maxScrollExtent}');
      pos.jumpTo(target);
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
