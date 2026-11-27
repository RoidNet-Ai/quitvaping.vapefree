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
  }) async {}
}

final reminderServiceProvider =
    Provider<ReminderService>((ref) => const ReminderService());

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
      final android = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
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
  }) async {
    try {
      await _init();
      await _plugin.cancelAllPendingNotifications();
      if (!enabled) return;
      final s = Strings(langCode);
      final quit = profile.quitAt;
      for (var i = 0; i < 14; i++) {
        var at = DateTime(now.year, now.month, now.day, minutesOfDay ~/ 60,
            minutesOfDay % 60).add(Duration(days: i));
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
}
