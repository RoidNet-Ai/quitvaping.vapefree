import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:quitvaping/core/models/models.dart';
import 'package:quitvaping/core/store/app_store.dart';

/// Fixed clock so tests and store screenshots are deterministic.
final DateTime seedNow = DateTime(2026, 11, 27, 9, 30, 0);

/// A user 12 days and 4 hours into their journey.
AppState seedState({bool arabic = false}) {
  final quit = seedNow.subtract(const Duration(days: 12, hours: 4, minutes: 17, seconds: 9));
  int ago(int days, int hours) =>
      seedNow.subtract(Duration(days: days, hours: hours)).millisecondsSinceEpoch;
  return AppState(
    onboardingDone: true,
    localeCode: arabic ? 'ar' : 'en',
    profile: Profile(
      quitAtMs: quit.millisecondsSinceEpoch,
      vapeType: VapeType.disposable,
      unitsPerWeek: 3,
      costPerUnit: 14,
      currency: arabic ? 'SAR' : 'USD',
      puffsPerUnit: 600,
      nicotineMgPerUnit: 40,
      bestStreakMs: const Duration(days: 5).inMilliseconds,
      goalName: arabic ? 'رحلة عائلية' : 'Weekend away',
      goalAmount: 200,
      buddyName: arabic ? 'أحمد' : 'Sam',
      buddyPhone: '+1 555 0100',
      reasons: arabic
          ? const ['عائلتي', 'تنفس أسهل', 'التحرر من الإدمان']
          : const ['My family', 'Breathe easier', 'Save money'],
    ),
    cravings: [
      CravingLog(id: 'c1', atMs: ago(0, 3), trigger: 'trgStress', intensity: 7, resisted: true),
      CravingLog(id: 'c2', atMs: ago(0, 9), trigger: 'trgAfterMeal', intensity: 5, resisted: true, note: arabic ? 'مشيت قليلاً' : 'Took a walk'),
      CravingLog(id: 'c3', atMs: ago(1, 2), trigger: 'trgCoffee', intensity: 6, resisted: true),
      CravingLog(id: 'c4', atMs: ago(2, 5), trigger: 'trgStress', intensity: 8, resisted: true),
      CravingLog(id: 'c5', atMs: ago(2, 12), trigger: 'trgBoredom', intensity: 4, resisted: false),
      CravingLog(id: 'c6', atMs: ago(3, 1), trigger: 'trgSocial', intensity: 7, resisted: true),
      CravingLog(id: 'c7', atMs: ago(4, 6), trigger: 'trgStress', intensity: 6, resisted: true),
      CravingLog(id: 'c8', atMs: ago(5, 3), trigger: 'trgMorning', intensity: 5, resisted: true),
      CravingLog(id: 'c9', atMs: ago(5, 14), trigger: 'trgAfterMeal', intensity: 6, resisted: true),
      CravingLog(id: 'c10', atMs: ago(6, 2), trigger: 'trgWork', intensity: 5, resisted: true),
    ],
    moods: [
      MoodEntry(id: 'm1', atMs: ago(0, 1), mood: 4, note: arabic ? 'أتنفس بشكل أفضل' : 'Breathing feels easier'),
      MoodEntry(id: 'm2', atMs: ago(2, 2), mood: 2),
    ],
    slips: [
      SlipLog(id: 's1', atMs: ago(12, 6), streakMs: const Duration(days: 5).inMilliseconds, reset: true),
    ],
  );
}

List<Override> seedOverrides({bool arabic = false}) => [
      initialStateProvider.overrideWithValue(seedState(arabic: arabic)),
      clockProvider.overrideWithValue(() => seedNow),
      liveClockProvider.overrideWithValue(false),
    ];
