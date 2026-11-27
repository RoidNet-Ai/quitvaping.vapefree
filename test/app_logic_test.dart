import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quitvaping/core/engine.dart';
import 'package:quitvaping/core/l10n/strings.dart';
import 'package:quitvaping/core/models/models.dart';

import 'seed.dart';

void main() {
  group('Progress', () {
    final profile = Profile(
      quitAtMs: seedNow
          .subtract(const Duration(days: 14))
          .millisecondsSinceEpoch,
      unitsPerWeek: 3,
      costPerUnit: 10,
      puffsPerUnit: 600,
      nicotineMgPerUnit: 40,
    );
    final p = Progress(profile, seedNow);

    test('money, puffs and nicotine scale with time', () {
      expect(p.unitsAvoided, closeTo(6, 0.001));
      expect(p.moneySaved, closeTo(60, 0.01));
      expect(p.puffsAvoided, 3600);
      expect(p.nicotineAvoidedMg, 240);
    });

    test('next milestone is one month after two weeks', () {
      expect(p.next?.key, 'ms1m');
      expect(p.previousAfter, const Duration(days: 14));
      expect(p.nextFraction, closeTo(0, 0.001));
    });

    test('a quit time in the future never goes negative', () {
      final future = Profile(
        quitAtMs: seedNow.add(const Duration(hours: 1)).millisecondsSinceEpoch,
      );
      expect(Progress(future, seedNow).smokeFree, Duration.zero);
    });

    test('best streak keeps the longest of stored and current', () {
      final withBest = profile.copyWith(
        bestStreakMs: const Duration(days: 30).inMilliseconds,
      );
      expect(Progress(withBest, seedNow).bestStreak, const Duration(days: 30));
    });

    test('all milestones reached after a year', () {
      final old = Profile(
        quitAtMs: seedNow
            .subtract(const Duration(days: 400))
            .millisecondsSinceEpoch,
      );
      final q = Progress(old, seedNow);
      expect(q.next, isNull);
      expect(q.nextFraction, 1);
    });
  });

  group('JSON', () {
    test('profile round trip', () {
      final back = Profile.fromJson(seedState().profile.toJson());
      expect(back.reasons, seedState().profile.reasons);
      expect(back.costPerUnit, 14);
      expect(back.vapeType, VapeType.disposable);
    });
  });

  group('Strings', () {
    final en = Strings.table['en']!;
    final ar = Strings.table['ar']!;

    test('EN and AR have the same keys', () {
      expect(ar.keys.toSet().difference(en.keys.toSet()), isEmpty);
      expect(en.keys.toSet().difference(ar.keys.toSet()), isEmpty);
    });

    test('every key used in code exists', () {
      final used = <String>{};
      final re = RegExp(r"tr\('([A-Za-z0-9]+)'");
      for (final f
          in Directory('lib')
              .listSync(recursive: true)
              .whereType<File>()
              .where((f) => f.path.endsWith('.dart'))) {
        used.addAll(
          re.allMatches(f.readAsStringSync()).map((m) => m.group(1)!),
        );
      }
      final dynamicKeys = <String>{
        ...triggerKeys,
        ...tipKeys,
        ...reasonKeys,
        for (final m in Milestone.all) ...[m.key, '${m.key}Body'],
        for (var i = 1; i <= 12; i++) 'm$i',
        for (var i = 1; i <= 5; i++) 'mood$i',
      };
      for (final k in {...used, ...dynamicKeys}) {
        expect(en.containsKey(k), isTrue, reason: 'missing EN key $k');
      }
    });

    test('placeholders match between languages', () {
      final ph = RegExp(r'\{[a-z]+\}');
      for (final k in en.keys) {
        final a = ph.allMatches(en[k]!).map((m) => m.group(0)).toSet();
        final b = ph.allMatches(ar[k]!).map((m) => m.group(0)).toSet();
        expect(b, a, reason: 'placeholder mismatch in $k');
      }
    });
  });
}
