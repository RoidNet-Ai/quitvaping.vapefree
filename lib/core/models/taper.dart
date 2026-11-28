/// A step-down plan: the weekly allowance falls in equal steps to zero.
class TaperPlan {
  const TaperPlan({
    required this.startMs,
    required this.weeks,
    required this.startPerWeek,
    this.uses = const {},
  });

  final int startMs;
  final int weeks;

  /// Uses per week when the plan began.
  final double startPerWeek;

  /// Day key (yyyy-mm-dd) to uses logged that day.
  final Map<String, int> uses;

  DateTime get start => DateTime.fromMillisecondsSinceEpoch(startMs);

  /// Zero-based week index for [now], capped at [weeks].
  int weekIndex(DateTime now) {
    final d = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(DateTime(start.year, start.month, start.day)).inDays;
    final w = d < 0 ? 0 : d ~/ 7;
    return w > weeks ? weeks : w;
  }

  bool isFinished(DateTime now) => weekIndex(now) >= weeks;

  /// Uses allowed in the week that contains [now] (0 once finished).
  int allowance(DateTime now) {
    final i = weekIndex(now);
    if (i >= weeks) return 0;
    return (startPerWeek * (1 - i / weeks)).round();
  }

  /// Uses logged in the current plan week.
  int usedThisWeek(DateTime now) {
    final i = weekIndex(now);
    final first = DateTime(
      start.year,
      start.month,
      start.day,
    ).add(Duration(days: i * 7));
    var n = 0;
    for (var k = 0; k < 7; k++) {
      n += uses[dayKey(first.add(Duration(days: k)))] ?? 0;
    }
    return n;
  }

  TaperPlan withUse(DateTime now, int delta) {
    final k = dayKey(now);
    final next = ((uses[k] ?? 0) + delta).clamp(0, 999);
    return TaperPlan(
      startMs: startMs,
      weeks: weeks,
      startPerWeek: startPerWeek,
      uses: {...uses, k: next},
    );
  }

  Map<String, dynamic> toJson() => {
    'startMs': startMs,
    'weeks': weeks,
    'startPerWeek': startPerWeek,
    'uses': uses,
  };

  factory TaperPlan.fromJson(Map<String, dynamic> j) => TaperPlan(
    startMs: (j['startMs'] as num).toInt(),
    weeks: (j['weeks'] as num).toInt(),
    startPerWeek: (j['startPerWeek'] as num).toDouble(),
    uses: {
      for (final e in ((j['uses'] as Map?) ?? const {}).entries)
        e.key.toString(): (e.value as num).toInt(),
    },
  );
}

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Consecutive days with a "vape free" check-in, counting back from today
/// (or from yesterday when today is not checked in yet).
int checkInStreak(Map<String, bool> checkIns, DateTime now) {
  var day = DateTime(now.year, now.month, now.day);
  if (checkIns[dayKey(day)] == false) return 0;
  if (checkIns[dayKey(day)] != true) {
    day = day.subtract(const Duration(days: 1));
  }
  var n = 0;
  while (checkIns[dayKey(day)] == true) {
    n++;
    day = day.subtract(const Duration(days: 1));
  }
  return n;
}
