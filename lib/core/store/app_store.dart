import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../models/taper.dart';

const _storageKey = 'quitvaping_state_v1';

/// Root application state: everything the app stores, in one JSON document.
class AppState {
  const AppState({
    this.profile = const Profile(),
    this.cravings = const [],
    this.moods = const [],
    this.slips = const [],
    this.localeCode = 'system',
    this.themeCode = 'system',
    this.onboardingDone = false,
    this.reminderOn = false,
    this.reminderMinutes = 20 * 60,
    this.riskOn = false,
    this.paywallShown = const {},
    this.taper,
    this.checkIns = const {},
  });

  final Profile profile;
  final List<CravingLog> cravings;
  final List<MoodEntry> moods;
  final List<SlipLog> slips;
  final String localeCode;
  final String themeCode;
  final bool onboardingDone;
  final bool reminderOn;

  /// Heads-up shortly before the hours when cravings usually hit.
  final bool riskOn;

  /// Reminder time as minutes after midnight (default 20:00).
  final int reminderMinutes;

  /// Paywall trigger ids already shown (onboarding, day3, welcome, craving)
  /// mapped to the time shown in ms, so each one appears once.
  final Map<String, int> paywallShown;

  /// Active taper plan, if any.
  final TaperPlan? taper;

  /// Daily check-ins: day key to "stayed vape free".
  final Map<String, bool> checkIns;

  int get resistedCount => cravings.where((c) => c.resisted).length;

  AppState copyWith({
    Profile? profile,
    List<CravingLog>? cravings,
    List<MoodEntry>? moods,
    List<SlipLog>? slips,
    String? localeCode,
    String? themeCode,
    bool? onboardingDone,
    bool? reminderOn,
    int? reminderMinutes,
    bool? riskOn,
    Map<String, int>? paywallShown,
    TaperPlan? taper,
    bool clearTaper = false,
    Map<String, bool>? checkIns,
  }) => AppState(
    profile: profile ?? this.profile,
    cravings: cravings ?? this.cravings,
    moods: moods ?? this.moods,
    slips: slips ?? this.slips,
    localeCode: localeCode ?? this.localeCode,
    themeCode: themeCode ?? this.themeCode,
    onboardingDone: onboardingDone ?? this.onboardingDone,
    reminderOn: reminderOn ?? this.reminderOn,
    reminderMinutes: reminderMinutes ?? this.reminderMinutes,
    riskOn: riskOn ?? this.riskOn,
    paywallShown: paywallShown ?? this.paywallShown,
    taper: clearTaper ? null : (taper ?? this.taper),
    checkIns: checkIns ?? this.checkIns,
  );

  Map<String, dynamic> toJson() => {
    'schema': 1,
    'profile': profile.toJson(),
    'cravings': cravings.map((c) => c.toJson()).toList(),
    'moods': moods.map((m) => m.toJson()).toList(),
    'slips': slips.map((s) => s.toJson()).toList(),
    'locale': localeCode,
    'theme': themeCode,
    'onboardingDone': onboardingDone,
    'reminderOn': reminderOn,
    'reminderMinutes': reminderMinutes,
    'riskOn': riskOn,
    'paywallShown': paywallShown,
    'taper': taper?.toJson(),
    'checkIns': checkIns,
  };

  factory AppState.fromJson(Map<String, dynamic> j) => AppState(
    profile: j['profile'] is Map
        ? Profile.fromJson(Map<String, dynamic>.from(j['profile'] as Map))
        : const Profile(),
    cravings: ((j['cravings'] as List?) ?? const [])
        .map((e) => CravingLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    moods: ((j['moods'] as List?) ?? const [])
        .map((e) => MoodEntry.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    slips: ((j['slips'] as List?) ?? const [])
        .map((e) => SlipLog.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    localeCode: (j['locale'] as String?) ?? 'system',
    themeCode: (j['theme'] as String?) ?? 'system',
    onboardingDone: (j['onboardingDone'] as bool?) ?? false,
    reminderOn: (j['reminderOn'] as bool?) ?? false,
    reminderMinutes: (j['reminderMinutes'] as num?)?.toInt() ?? 20 * 60,
    riskOn: (j['riskOn'] as bool?) ?? false,
    paywallShown: {
      for (final e in ((j['paywallShown'] as Map?) ?? const {}).entries)
        e.key.toString(): (e.value as num).toInt(),
    },
    taper: j['taper'] is Map
        ? TaperPlan.fromJson(Map<String, dynamic>.from(j['taper'] as Map))
        : null,
    checkIns: {
      for (final e in ((j['checkIns'] as Map?) ?? const {}).entries)
        e.key.toString(): e.value == true,
    },
  );
}

/// Loads the persisted state from disk before runApp.
Future<AppState> loadInitialState() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw == null) return const AppState();
    return AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (e) {
    debugPrint('State load failed, starting empty: $e');
    return const AppState();
  }
}

final initialStateProvider = Provider<AppState>(
  (ref) => throw UnimplementedError('initialStateProvider must be overridden'),
);

/// The app clock. Tests override it with a fixed time.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// False in tests so the 1 s ticker does not keep the frame scheduler busy.
final liveClockProvider = Provider<bool>((ref) => true);

class AppController extends Notifier<AppState> {
  @override
  AppState build() => ref.read(initialStateProvider);

  Future<void> _persist(AppState s) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_storageKey, jsonEncode(s.toJson()));
    } catch (e) {
      debugPrint('State save failed: $e');
    }
  }

  void _set(AppState s) {
    state = s;
    _persist(s);
  }

  DateTime _now() => ref.read(clockProvider)();

  String _newId() =>
      _now().microsecondsSinceEpoch.toRadixString(36) +
      (state.cravings.length + state.moods.length + state.slips.length)
          .toRadixString(36);

  void setLocale(String code) => _set(state.copyWith(localeCode: code));
  void setReminder({required bool on, int? minutes}) => _set(
    state.copyWith(
      reminderOn: on,
      reminderMinutes: minutes ?? state.reminderMinutes,
    ),
  );

  void setRisk(bool on) => _set(state.copyWith(riskOn: on));

  /// Marks a paywall trigger as shown so it is not repeated.
  void markPaywall(String id) => _set(
    state.copyWith(
      paywallShown: {...state.paywallShown, id: _now().millisecondsSinceEpoch},
    ),
  );

  void startTaper(int weeks) => _set(
    state.copyWith(
      taper: TaperPlan(
        startMs: _now().millisecondsSinceEpoch,
        weeks: weeks,
        startPerWeek: state.profile.unitsPerWeek,
      ),
    ),
  );

  void endTaper() => _set(state.copyWith(clearTaper: true));

  void logTaperUse(int delta) {
    final t = state.taper;
    if (t != null) _set(state.copyWith(taper: t.withUse(_now(), delta)));
  }

  /// Ends the taper and starts the quit timer now.
  void quitFromTaper() => _set(
    state.copyWith(
      clearTaper: true,
      profile: state.profile.copyWith(quitAtMs: _now().millisecondsSinceEpoch),
    ),
  );

  void setCheckIn(bool vapeFree) => _set(
    state.copyWith(checkIns: {...state.checkIns, dayKey(_now()): vapeFree}),
  );

  void setTheme(String code) => _set(state.copyWith(themeCode: code));

  void completeOnboarding(Profile profile) =>
      _set(state.copyWith(profile: profile, onboardingDone: true));

  void updateProfile(Profile profile) => _set(state.copyWith(profile: profile));

  void addCraving({
    required String trigger,
    required int intensity,
    required bool resisted,
    String note = '',
  }) {
    final log = CravingLog(
      id: _newId(),
      atMs: _now().millisecondsSinceEpoch,
      trigger: trigger,
      intensity: intensity,
      resisted: resisted,
      note: note,
    );
    _set(state.copyWith(cravings: [log, ...state.cravings]));
  }

  void addMood(int mood, String note) {
    final entry = MoodEntry(
      id: _newId(),
      atMs: _now().millisecondsSinceEpoch,
      mood: mood,
      note: note,
    );
    _set(state.copyWith(moods: [entry, ...state.moods]));
  }

  void deleteCraving(String id) => _set(
    state.copyWith(cravings: state.cravings.where((c) => c.id != id).toList()),
  );

  void deleteMood(String id) => _set(
    state.copyWith(moods: state.moods.where((m) => m.id != id).toList()),
  );

  void deleteSlip(String id) => _set(
    state.copyWith(slips: state.slips.where((s) => s.id != id).toList()),
  );

  /// Records a slip. With [reset] the timer restarts and the best streak
  /// is kept.
  void recordSlip({required bool reset}) {
    final now = _now();
    final quit = state.profile.quitAt ?? now;
    final streak = now.difference(quit);
    final streakMs = streak.isNegative ? 0 : streak.inMilliseconds;
    final slip = SlipLog(
      id: _newId(),
      atMs: now.millisecondsSinceEpoch,
      streakMs: streakMs,
      reset: reset,
    );
    var profile = state.profile;
    if (reset) {
      profile = profile.copyWith(
        quitAtMs: now.millisecondsSinceEpoch,
        bestStreakMs: streakMs > profile.bestStreakMs
            ? streakMs
            : profile.bestStreakMs,
      );
    }
    _set(state.copyWith(profile: profile, slips: [slip, ...state.slips]));
  }

  Future<void> eraseAll() async {
    final keepLocale = state.localeCode;
    final keepTheme = state.themeCode;
    _set(AppState(localeCode: keepLocale, themeCode: keepTheme));
  }
}

final appProvider = NotifierProvider<AppController, AppState>(
  AppController.new,
);
