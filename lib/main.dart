import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
  try {
    await loadEntitlementCache();
  } catch (_) {}
  initAds(); // not awaited: never blocks launch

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
  adsSuppressed = () =>
      container.read(proProvider) || container.read(noAdsProvider);
  // Billing first: ads are only requested while the user is not Pro.
  unawaited(
    container
        .read(purchaseServiceProvider)
        .init(
          container.read(proProvider.notifier).set,
          onNoAds: container.read(noAdsProvider.notifier).set,
        ),
  );

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const QuitVapingApp(),
    ),
  );
}
