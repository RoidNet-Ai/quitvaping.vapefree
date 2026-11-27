import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/ads/ad_banner.dart';
import 'core/firebase/firebase_init.dart';
import 'core/purchases/pro.dart';
import 'core/reminders.dart';
import 'core/risk.dart';
import 'core/widget_sync.dart';
import 'core/store/app_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initFirebase();
  final initial = await loadInitialState();
  initAds(); // not awaited: never blocks launch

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
      riskHours: initial.riskOn
          ? riskHours(initial.cravings, DateTime.now())
          : const [],
    );
  }

  final container = ProviderContainer(
    overrides: [
      initialStateProvider.overrideWithValue(initial),
      reminderServiceProvider.overrideWithValue(reminders),
      widgetSyncProvider.overrideWithValue(const HomeWidgetSync()),
    ],
  );
  // Billing first: ads are only requested while the user is not Pro.
  unawaited(
    container
        .read(purchaseServiceProvider)
        .init(container.read(proProvider.notifier).set),
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const QuitVapingApp(),
    ),
  );
}
