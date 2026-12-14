import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    as fln;
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'reminder_planner.dart';

/// Platform side of local notifications (Android via
/// flutter_local_notifications; a no-op on web). Every call is best-effort:
/// a notifications failure must never break app startup or bill entry.
abstract final class NotificationService {
  static final _plugin = fln.FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> ensureInitialized() async {
    if (kIsWeb || _initialized) return;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
      await _plugin.initialize(
        settings: const fln.InitializationSettings(
          android: fln.AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: fln.DarwinInitializationSettings(),
          macOS: fln.DarwinInitializationSettings(),
        ),
      );
      _initialized = true;
    } catch (_) {
      // Notifications are an enhancement; the app works without them.
    }
  }

  /// Android 13+ runtime permission. Returns true when granted.
  static Future<bool> requestPermission() async {
    if (kIsWeb) return false;
    try {
      await ensureInitialized();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            fln.AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> areEnabled() async {
    if (kIsWeb) return false;
    try {
      await ensureInitialized();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            fln.AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Replaces all scheduled reminders with [items] (cancel + re-plan).
  /// Inexact alarms are used deliberately so no exact-alarm permission is
  /// needed on Android 14+.
  static Future<void> reschedule(List<PlannedNotification> items) async {
    if (kIsWeb) return;
    try {
      await ensureInitialized();
      if (!_initialized) return;
      await _plugin.cancelAll();
      const details = fln.NotificationDetails(
        android: fln.AndroidNotificationDetails(
          'courierdesk_reminders',
          'CourierDesk reminders',
          channelDescription: 'Due bills, follow-ups and backup reminders.',
          importance: fln.Importance.defaultImportance,
          priority: fln.Priority.defaultPriority,
        ),
      );
      for (final item in items) {
        await _plugin.zonedSchedule(
          id: item.id,
          title: item.title,
          body: item.body,
          scheduledDate: tz.TZDateTime.from(item.scheduledAt, tz.local),
          notificationDetails: details,
          androidScheduleMode: fln.AndroidScheduleMode.inexactAllowWhileIdle,
          payload: item.payload,
        );
      }
    } catch (_) {
      // Best-effort: see class doc.
    }
  }

  /// Shows a reminder immediately (Linux has no OS scheduler, so the app
  /// fires it while it runs). Best-effort like the rest of this class.
  static Future<void> showNow(PlannedNotification item) async {
    if (kIsWeb) return;
    try {
      await ensureInitialized();
      if (!_initialized) return;
      const details = fln.NotificationDetails(
        android: fln.AndroidNotificationDetails(
          'courierdesk_reminders',
          'CourierDesk reminders',
          channelDescription: 'Due bills, follow-ups and backup reminders.',
          importance: fln.Importance.defaultImportance,
          priority: fln.Priority.defaultPriority,
        ),
        linux: fln.LinuxNotificationDetails(),
      );
      await _plugin.show(
        id: item.id,
        title: item.title,
        body: item.body,
        notificationDetails: details,
        payload: item.payload,
      );
    } catch (_) {
      // Best-effort: see class doc.
    }
  }
}
