// Plain data models. Everything serialises to JSON for local storage.

enum VapeType { disposable, pod, liquid }

VapeType vapeTypeFrom(String? v) =>
    VapeType.values.firstWhere((t) => t.name == v, orElse: () => VapeType.disposable);

/// Typical starting estimates per vape type (editable by the user).
class VapeDefaults {
  const VapeDefaults(this.puffs, this.nicotineMg, this.cost, this.perWeek);
  final int puffs;
  final int nicotineMg;
  final double cost;
  final double perWeek;

  static VapeDefaults of(VapeType t) => switch (t) {
        VapeType.disposable => const VapeDefaults(600, 40, 12, 2),
        VapeType.pod => const VapeDefaults(200, 50, 6, 3),
        VapeType.liquid => const VapeDefaults(1500, 90, 15, 1),
      };
}

class Currency {
  const Currency(this.code, this.symbol, {this.prefix = false});
  final String code;
  final String symbol;
  final bool prefix;

  static const all = <Currency>[
    Currency('USD', r'$', prefix: true),
    Currency('EUR', '€', prefix: true),
    Currency('GBP', '£', prefix: true),
    Currency('CAD', r'C$', prefix: true),
    Currency('AUD', r'A$', prefix: true),
    Currency('TRY', '₺', prefix: true),
    Currency('SAR', 'SAR'),
    Currency('AED', 'AED'),
    Currency('QAR', 'QAR'),
    Currency('KWD', 'KWD'),
    Currency('BHD', 'BHD'),
    Currency('OMR', 'OMR'),
    Currency('EGP', 'EGP'),
    Currency('JOD', 'JOD'),
    Currency('MAD', 'MAD'),
  ];

  static Currency byCode(String code) =>
      all.firstWhere((c) => c.code == code, orElse: () => all.first);
}

class Profile {
  const Profile({
    this.quitAtMs,
    this.vapeType = VapeType.disposable,
    this.unitsPerWeek = 2,
    this.costPerUnit = 12,
    this.currency = 'USD',
    this.puffsPerUnit = 600,
    this.nicotineMgPerUnit = 40,
    this.reasons = const [],
    this.bestStreakMs = 0,
    this.goalName = '',
    this.goalAmount = 0,
    this.buddyName = '',
    this.buddyPhone = '',
  });

  /// Epoch milliseconds of the last vape. Null until onboarding finishes.
  final int? quitAtMs;
  final VapeType vapeType;
  final double unitsPerWeek;
  final double costPerUnit;
  final String currency;
  final int puffsPerUnit;
  final int nicotineMgPerUnit;
  final List<String> reasons;
  final int bestStreakMs;

  /// Optional savings goal (what the money is for) and a support buddy.
  final String goalName;
  final double goalAmount;
  final String buddyName;
  final String buddyPhone;

  DateTime? get quitAt =>
      quitAtMs == null ? null : DateTime.fromMillisecondsSinceEpoch(quitAtMs!);

  Profile copyWith({
    int? quitAtMs,
    VapeType? vapeType,
    double? unitsPerWeek,
    double? costPerUnit,
    String? currency,
    int? puffsPerUnit,
    int? nicotineMgPerUnit,
    List<String>? reasons,
    int? bestStreakMs,
    String? goalName,
    double? goalAmount,
    String? buddyName,
    String? buddyPhone,
  }) =>
      Profile(
        quitAtMs: quitAtMs ?? this.quitAtMs,
        vapeType: vapeType ?? this.vapeType,
        unitsPerWeek: unitsPerWeek ?? this.unitsPerWeek,
        costPerUnit: costPerUnit ?? this.costPerUnit,
        currency: currency ?? this.currency,
        puffsPerUnit: puffsPerUnit ?? this.puffsPerUnit,
        nicotineMgPerUnit: nicotineMgPerUnit ?? this.nicotineMgPerUnit,
        reasons: reasons ?? this.reasons,
        bestStreakMs: bestStreakMs ?? this.bestStreakMs,
        goalName: goalName ?? this.goalName,
        goalAmount: goalAmount ?? this.goalAmount,
        buddyName: buddyName ?? this.buddyName,
        buddyPhone: buddyPhone ?? this.buddyPhone,
      );

  Map<String, dynamic> toJson() => {
        'quitAt': quitAtMs,
        'type': vapeType.name,
        'unitsPerWeek': unitsPerWeek,
        'cost': costPerUnit,
        'currency': currency,
        'puffs': puffsPerUnit,
        'nicotine': nicotineMgPerUnit,
        'reasons': reasons,
        'best': bestStreakMs,
        'goalName': goalName,
        'goalAmount': goalAmount,
        'buddyName': buddyName,
        'buddyPhone': buddyPhone,
      };

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        quitAtMs: (j['quitAt'] as num?)?.toInt(),
        vapeType: vapeTypeFrom(j['type'] as String?),
        unitsPerWeek: (j['unitsPerWeek'] as num?)?.toDouble() ?? 2,
        costPerUnit: (j['cost'] as num?)?.toDouble() ?? 12,
        currency: (j['currency'] as String?) ?? 'USD',
        puffsPerUnit: (j['puffs'] as num?)?.toInt() ?? 600,
        nicotineMgPerUnit: (j['nicotine'] as num?)?.toInt() ?? 40,
        reasons: ((j['reasons'] as List?) ?? const []).cast<String>(),
        bestStreakMs: (j['best'] as num?)?.toInt() ?? 0,
        goalName: (j['goalName'] as String?) ?? '',
        goalAmount: (j['goalAmount'] as num?)?.toDouble() ?? 0,
        buddyName: (j['buddyName'] as String?) ?? '',
        buddyPhone: (j['buddyPhone'] as String?) ?? '',
      );
}

/// A craving the user logged, through the SOS flow.
class CravingLog {
  const CravingLog({
    required this.id,
    required this.atMs,
    required this.trigger,
    required this.intensity,
    required this.resisted,
    this.note = '',
  });

  final String id;
  final int atMs;

  /// Trigger key such as `trgStress`.
  final String trigger;
  final int intensity;
  final bool resisted;
  final String note;

  DateTime get at => DateTime.fromMillisecondsSinceEpoch(atMs);

  Map<String, dynamic> toJson() => {
        'id': id,
        'at': atMs,
        'trigger': trigger,
        'intensity': intensity,
        'resisted': resisted,
        'note': note,
      };

  factory CravingLog.fromJson(Map<String, dynamic> j) => CravingLog(
        id: j['id'] as String,
        atMs: (j['at'] as num).toInt(),
        trigger: (j['trigger'] as String?) ?? 'trgOther',
        intensity: (j['intensity'] as num?)?.toInt() ?? 5,
        resisted: (j['resisted'] as bool?) ?? true,
        note: (j['note'] as String?) ?? '',
      );
}

class MoodEntry {
  const MoodEntry({
    required this.id,
    required this.atMs,
    required this.mood,
    this.note = '',
  });

  final String id;
  final int atMs;

  /// 1 (rough) to 5 (great).
  final int mood;
  final String note;

  DateTime get at => DateTime.fromMillisecondsSinceEpoch(atMs);

  Map<String, dynamic> toJson() =>
      {'id': id, 'at': atMs, 'mood': mood, 'note': note};

  factory MoodEntry.fromJson(Map<String, dynamic> j) => MoodEntry(
        id: j['id'] as String,
        atMs: (j['at'] as num).toInt(),
        mood: (j['mood'] as num?)?.toInt() ?? 3,
        note: (j['note'] as String?) ?? '',
      );
}

/// A slip: the user vaped again. Stores how long the streak was.
class SlipLog {
  const SlipLog({
    required this.id,
    required this.atMs,
    required this.streakMs,
    required this.reset,
  });

  final String id;
  final int atMs;
  final int streakMs;
  final bool reset;

  DateTime get at => DateTime.fromMillisecondsSinceEpoch(atMs);

  Map<String, dynamic> toJson() =>
      {'id': id, 'at': atMs, 'streak': streakMs, 'reset': reset};

  factory SlipLog.fromJson(Map<String, dynamic> j) => SlipLog(
        id: j['id'] as String,
        atMs: (j['at'] as num).toInt(),
        streakMs: (j['streak'] as num?)?.toInt() ?? 0,
        reset: (j['reset'] as bool?) ?? false,
      );
}
