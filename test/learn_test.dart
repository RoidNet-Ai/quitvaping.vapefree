import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/l10n/strings.dart';
import 'package:quitvaping/core/purchases/pro.dart';
import 'package:quitvaping/features/learn/learn_page.dart';

import 'paywall_test.dart' show FakePurchaseService;
import 'seed.dart';
import 'widget_test.dart' show wrap, tall;

void main() {
  test('lesson and exercise keys match the constants in every language', () {
    for (final code in Strings.supported) {
      final t = Strings.table[code]!;
      for (var i = 0; i < lessonCount; i++) {
        expect(
          t[lessonKey(i, 'T')],
          isNotNull,
          reason: '$code ${lessonKey(i, 'T')}',
        );
        expect(t[lessonKey(i, 'B')], isNotNull);
      }
      expect(t.containsKey(lessonKey(lessonCount, 'T')), false);
      for (var j = 0; j < exerciseSteps.length; j++) {
        for (var k = 1; k <= exerciseSteps[j]; k++) {
          expect(t['ex${j + 1}s$k'], isNotNull, reason: '$code ex${j + 1}s$k');
        }
        expect(t.containsKey('ex${j + 1}s${exerciseSteps[j] + 1}'), false);
      }
    }
    expect(lessonCount, greaterThanOrEqualTo(30));
    expect(freeLessons / lessonCount, greaterThanOrEqualTo(0.35));
  });

  testWidgets('free users see 35% open lessons, the rest are locked', (
    tester,
  ) async {
    await tall(tester);
    final List<Override> o = [
      ...seedOverrides(),
      purchaseServiceProvider.overrideWithValue(FakePurchaseService()),
    ];
    await tester.pumpWidget(wrap(const LearnPage(), overrides: o));
    await tester.pumpAndSettle();
    expect(
      find.byIcon(Icons.lock_outline_rounded),
      findsNWidgets(lessonCount - freeLessons),
    );
    await tester.tap(find.text('Cravings come in waves'));
    await tester.pumpAndSettle();
    expect(find.textContaining('rises, peaks and fades'), findsOneWidget);
  });

  testWidgets('exercise walks through its steps', (tester) async {
    await tall(tester);
    await tester.pumpWidget(wrap(const ExercisePage(index: 2)));
    await tester.pumpAndSettle();
    expect(find.text('Step 1 of 4'), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();
    }
    expect(find.text('Step 4 of 4'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
  });
}
