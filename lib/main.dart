import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/reminders.dart';
import 'core/store/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final initial = await loadInitialState();

  // Smart review prompt: 3rd open, 3 s after launch.
  try {
    final prefs = await SharedPreferences.getInstance();
    final opens = (prefs.getInt('open_count') ?? 0) + 1;
    await prefs.setInt('open_count', opens);
    if (opens == 3) {
      Future.delayed(const Duration(seconds: 3), () async {
        final r = InAppReview.instance;
        if (await r.isAvailable()) await r.requestReview();
      });
    }
  } catch (e) {
    debugPrint('Review prompt skipped: $e');
  }

  final reminders = LocalReminderService();
  // Re-arm the next two weeks of reminders on every launch.
  if (initial.reminderOn) {
    final code = initial.localeCode == 'system'
        ? WidgetsBinding.instance.platformDispatcher.locale.languageCode
        : initial.localeCode;
    reminders.schedule(
      enabled: true,
      minutesOfDay: initial.reminderMinutes,
      langCode: code,
      profile: initial.profile,
      now: DateTime.now(),
    );
  }

  runApp(ProviderScope(
    overrides: [
      initialStateProvider.overrideWithValue(initial),
      reminderServiceProvider.overrideWithValue(reminders),
    ],
    child: const QuitVapingApp(),
  ));
}
