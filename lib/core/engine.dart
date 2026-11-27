import 'models/models.dart';

/// Derived progress numbers. Pure functions of the profile and the clock.
class Progress {
  Progress(this.profile, this.now);

  final Profile profile;
  final DateTime now;

  Duration get smokeFree {
    final q = profile.quitAt;
    if (q == null) return Duration.zero;
    final d = now.difference(q);
    return d.isNegative ? Duration.zero : d;
  }

  double get _days => smokeFree.inSeconds / Duration.secondsPerDay;

  double get unitsAvoided => profile.unitsPerWeek * _days / 7;
  double get moneySaved => unitsAvoided * profile.costPerUnit;
  int get puffsAvoided => (unitsAvoided * profile.puffsPerUnit).floor();
  int get nicotineAvoidedMg =>
      (unitsAvoided * profile.nicotineMgPerUnit).floor();

  Duration get bestStreak {
    final best = Duration(milliseconds: profile.bestStreakMs);
    return smokeFree > best ? smokeFree : best;
  }

  /// The first milestone not yet reached, or null when all are done.
  Milestone? get next {
    for (final m in Milestone.all) {
      if (smokeFree < m.after) return m;
    }
    return null;
  }

  /// The last reached milestone's time (zero before the first).
  Duration get previousAfter {
    var prev = Duration.zero;
    for (final m in Milestone.all) {
      if (smokeFree >= m.after) prev = m.after;
    }
    return prev;
  }

  /// 0..1 progress between the previous milestone and the next.
  double get nextFraction {
    final n = next;
    if (n == null) return 1;
    final span = (n.after - previousAfter).inSeconds;
    if (span <= 0) return 1;
    return ((smokeFree - previousAfter).inSeconds / span).clamp(0.0, 1.0);
  }
}

class Milestone {
  const Milestone(this.key, this.after);

  /// String-table key prefix: `<key>` is the title, `<key>Body` the text.
  final String key;
  final Duration after;

  static const all = <Milestone>[
    Milestone('ms20m', Duration(minutes: 20)),
    Milestone('ms8h', Duration(hours: 8)),
    Milestone('ms24h', Duration(hours: 24)),
    Milestone('ms48h', Duration(hours: 48)),
    Milestone('ms72h', Duration(hours: 72)),
    Milestone('ms1w', Duration(days: 7)),
    Milestone('ms2w', Duration(days: 14)),
    Milestone('ms1m', Duration(days: 30)),
    Milestone('ms3m', Duration(days: 90)),
    Milestone('ms6m', Duration(days: 180)),
    Milestone('ms1y', Duration(days: 365)),
  ];
}

const triggerKeys = <String>[
  'trgStress',
  'trgBoredom',
  'trgAfterMeal',
  'trgCoffee',
  'trgSocial',
  'trgAlcohol',
  'trgWork',
  'trgMorning',
  'trgMood',
  'trgOther',
];

const tipKeys = <String>[
  'tip1',
  'tip2',
  'tip3',
  'tip4',
  'tip5',
  'tip6',
  'tip7',
  'tip8',
  'tip9',
  'tip10',
  'tip11',
  'tip12',
];

/// Suggested quit reasons (string-table keys).
const reasonKeys = <String>[
  'reasonHealth',
  'reasonMoney',
  'reasonFamily',
  'reasonSport',
  'reasonFreedom',
  'reasonBreath',
  'reasonFocus',
  'reasonExample',
];
