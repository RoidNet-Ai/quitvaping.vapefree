import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'l10n/strings.dart';
import 'models/models.dart';

/// Daily check-in reminders. The default implementation does nothing so
/// tests and unsupported platforms stay silent.
class ReminderService {
  const ReminderService();

  /// Asks for notification permission. Returns true when allowed.
  Future<bool> requestPermission() async => false;

  /// Replaces all pending reminders with the next two weeks of check-ins.
  Future<void> schedule({
    required bool enabled,
    required int minutesOfDay,
    required String langCode,
    required Profile profile,
    required DateTime now,
    List<int> riskHours = const [],
  }) async {}

  /// One-off reminder the day before a free trial ends.
  Future<void> scheduleTrialEnd({
    required String langCode,
    required DateTime at,
  }) async {}
}

final reminderServiceProvider = Provider<ReminderService>(
  (ref) => const ReminderService(),
);

/// Android implementation using local notifications only (no server).
class LocalReminderService extends ReminderService {
  LocalReminderService();

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> requestPermission() async {
    try {
      await _init();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (e) {
      debugPrint('Notification permission failed: $e');
      return false;
    }
  }

  @override
  Future<void> schedule({
    required bool enabled,
    required int minutesOfDay,
    required String langCode,
    required Profile profile,
    required DateTime now,
    List<int> riskHours = const [],
  }) async {
    try {
      await _init();
      for (var i = 0; i < 14; i++) {
        await _plugin.cancel(id: 100 + i);
      }
      for (var i = 0; i < 28; i++) {
        await _plugin.cancel(id: 120 + i);
      }
      if (!enabled) return;
      final s = Strings(langCode);
      // Heads-up 30 minutes before each risky hour, ids 120-147.
      for (var k = 0; k < riskHours.length && k < 2; k++) {
        for (var i = 0; i < 14; i++) {
          final at = DateTime(
            now.year,
            now.month,
            now.day,
            riskHours[k],
          ).add(Duration(days: i)).subtract(const Duration(minutes: 30));
          if (!at.isAfter(now)) continue;
          await _plugin.zonedSchedule(
            id: 120 + k * 14 + i,
            title: s.t('riskTitle'),
            body: s.t('riskBody'),
            scheduledDate: tz.TZDateTime.from(at, tz.UTC),
            notificationDetails: NotificationDetails(
              android: AndroidNotificationDetails(
                'risk_time',
                s.t('riskChannel'),
                importance: Importance.defaultImportance,
                priority: Priority.defaultPriority,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
      final quit = profile.quitAt;
      for (var i = 0; i < 14; i++) {
        var at = DateTime(
          now.year,
          now.month,
          now.day,
          minutesOfDay ~/ 60,
          minutesOfDay % 60,
        ).add(Duration(days: i));
        if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
        final days = quit == null ? 0 : at.difference(quit).inDays;
        final body = switch (i % 3) {
          0 => s.t('remBody1', {'days': '$days'}),
          1 => s.t('remBody2'),
          _ => s.t('remBody3'),
        };
        await _plugin.zonedSchedule(
          id: 100 + i,
          title: s.t('appName'),
          body: body,
          scheduledDate: tz.TZDateTime.from(at, tz.UTC),
          notificationDetails: NotificationDetails(
            android: AndroidNotificationDetails(
              'daily_checkin',
              s.t('remChannel'),
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('Reminder scheduling failed: $e');
    }
  }

  @override
  Future<void> scheduleTrialEnd({
    required String langCode,
    required DateTime at,
  }) async {
    try {
      await _init();
      final s = Strings(langCode);
      var when = DateTime(at.year, at.month, at.day, 18);
      if (!when.isAfter(DateTime.now())) {
        when = DateTime.now().add(const Duration(hours: 1));
      }
      await _plugin.zonedSchedule(
        id: 99,
        title: s.t('trialEndTitle'),
        body: s.t('trialEndBody'),
        scheduledDate: tz.TZDateTime.from(when, tz.UTC),
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            'trial_end',
            s.t('trialEndTitle'),
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Trial reminder failed: $e');
    }
  }
}
