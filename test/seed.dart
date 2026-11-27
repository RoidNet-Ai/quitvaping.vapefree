import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:quitvaping/core/models/models.dart';
import 'package:quitvaping/core/store/app_store.dart';

/// Fixed clock so tests and store screenshots are deterministic.
final DateTime seedNow = DateTime(2026, 11, 27, 9, 30, 0);

/// A user 12 days and 4 hours into their journey.
AppState seedState({String lang = 'en'}) {
  // Per-language demo content: currency, price, goal, buddy, reasons, notes.
  const demo = <String, _Demo>{
    'en': _Demo(
      'USD',
      14,
      200,
      'Weekend away',
      'Sam',
      ['My family', 'Breathe easier', 'Save money'],
      'Took a walk',
      'Breathing feels easier',
    ),
    'ar': _Demo(
      'SAR',
      14,
      200,
      'رحلة عائلية',
      'أحمد',
      ['عائلتي', 'تنفس أسهل', 'التحرر من الإدمان'],
      'مشيت قليلاً',
      'أتنفس بشكل أفضل',
    ),
    'tr': _Demo(
      'TRY',
      450,
      6000,
      'Hafta sonu tatili',
      'Ahmet',
      ['Ailem', 'Daha rahat nefes', 'Para biriktirmek'],
      'Kısa bir yürüyüş yaptım',
      'Daha rahat nefes alıyorum',
    ),
    'es': _Demo(
      'EUR',
      12,
      200,
      'Escapada de fin de semana',
      'Lucía',
      ['Mi familia', 'Respirar mejor', 'Ahorrar dinero'],
      'Di un paseo',
      'Respiro mejor',
    ),
    'de': _Demo(
      'EUR',
      12,
      200,
      'Wochenendtrip',
      'Jonas',
      ['Meine Familie', 'Leichter atmen', 'Geld sparen'],
      'Bin spazieren gegangen',
      'Ich atme leichter',
    ),
    'fr': _Demo(
      'EUR',
      12,
      200,
      'Week-end en amoureux',
      'Camille',
      ['Ma famille', 'Mieux respirer', 'Économiser'],
      'Une petite marche',
      'Je respire mieux',
    ),
  };
  final d = demo[lang]!;
  final quit = seedNow.subtract(
    const Duration(days: 12, hours: 4, minutes: 17, seconds: 9),
  );
  int ago(int days, int hours) => seedNow
      .subtract(Duration(days: days, hours: hours))
      .millisecondsSinceEpoch;
  return AppState(
    onboardingDone: true,
    localeCode: lang,
    profile: Profile(
      quitAtMs: quit.millisecondsSinceEpoch,
      vapeType: VapeType.disposable,
      unitsPerWeek: 3,
      costPerUnit: d.cost,
      currency: d.currency,
      puffsPerUnit: 600,
      nicotineMgPerUnit: 40,
      bestStreakMs: const Duration(days: 5).inMilliseconds,
      goalName: d.goal,
      goalAmount: d.goalAmount,
      buddyName: d.buddy,
      buddyPhone: '+1 555 0100',
      reasons: d.reasons,
    ),
    cravings: [
      CravingLog(
        id: 'c1',
        atMs: ago(0, 3),
        trigger: 'trgStress',
        intensity: 7,
        resisted: true,
      ),
      CravingLog(
        id: 'c2',
        atMs: ago(0, 9),
        trigger: 'trgAfterMeal',
        intensity: 5,
        resisted: true,
        note: d.walkNote,
      ),
      CravingLog(
        id: 'c3',
        atMs: ago(1, 2),
        trigger: 'trgCoffee',
        intensity: 6,
        resisted: true,
      ),
      CravingLog(
        id: 'c4',
        atMs: ago(2, 5),
        trigger: 'trgStress',
        intensity: 8,
        resisted: true,
      ),
      CravingLog(
        id: 'c5',
        atMs: ago(2, 12),
        trigger: 'trgBoredom',
        intensity: 4,
        resisted: false,
      ),
      CravingLog(
        id: 'c6',
        atMs: ago(3, 1),
        trigger: 'trgSocial',
        intensity: 7,
        resisted: true,
      ),
      CravingLog(
        id: 'c7',
        atMs: ago(4, 6),
        trigger: 'trgStress',
        intensity: 6,
        resisted: true,
      ),
      CravingLog(
        id: 'c8',
        atMs: ago(5, 3),
        trigger: 'trgMorning',
        intensity: 5,
        resisted: true,
      ),
      CravingLog(
        id: 'c9',
        atMs: ago(5, 14),
        trigger: 'trgAfterMeal',
        intensity: 6,
        resisted: true,
      ),
      CravingLog(
        id: 'c10',
        atMs: ago(6, 2),
        trigger: 'trgWork',
        intensity: 5,
        resisted: true,
      ),
    ],
    moods: [
      MoodEntry(id: 'm1', atMs: ago(0, 1), mood: 4, note: d.moodNote),
      MoodEntry(id: 'm2', atMs: ago(2, 2), mood: 2),
    ],
    slips: [
      SlipLog(
        id: 's1',
        atMs: ago(12, 6),
        streakMs: const Duration(days: 5).inMilliseconds,
        reset: true,
      ),
    ],
  );
}

List<Override> seedOverrides({String lang = 'en'}) => [
  initialStateProvider.overrideWithValue(seedState(lang: lang)),
  clockProvider.overrideWithValue(() => seedNow),
  liveClockProvider.overrideWithValue(false),
];

class _Demo {
  const _Demo(
    this.currency,
    this.cost,
    this.goalAmount,
    this.goal,
    this.buddy,
    this.reasons,
    this.walkNote,
    this.moodNote,
  );
  final String currency;
  final double cost;
  final double goalAmount;
  final String goal;
  final String buddy;
  final List<String> reasons;
  final String walkNote;
  final String moodNote;
}
