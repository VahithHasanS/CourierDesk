import '../notifications/notification_service.dart';
import '../notifications/reminder_planner.dart';
import 'app_platform.dart';

/// Reminder delivery behind a capability-aware seam.
///
/// Android, iOS, macOS and Windows schedule with the OS. Linux exposes only
/// `show()` (no scheduling in `flutter_local_notifications_linux` 9.x), so
/// [needsInAppScheduler] is true there and D4 adds an in-app scheduler that
/// fires while the window is open. Web has no reminder engine at all.
abstract interface class NotificationsPort {
  /// The OS can fire scheduled reminders while the app is closed.
  bool get canScheduleNatively;

  /// The app must fire reminders itself (Linux desktop).
  bool get needsInAppScheduler;

  /// Prepares the notification plugin.
  Future<void> initialise();

  /// Asks for the runtime permission. Returns true when granted.
  Future<bool> requestPermission();

  /// Whether notifications are currently allowed by the OS.
  Future<bool> areEnabled();

  /// Replaces every scheduled reminder with [items].
  Future<void> replaceSchedule(List<PlannedNotification> items);
}

/// Native implementation delegating to [NotificationService].
class NativeNotificationsPort implements NotificationsPort {
  const NativeNotificationsPort({this.platform});

  /// Injectable for tests; defaults to [AppPlatform.current].
  final AppPlatform? platform;

  AppPlatform get _platform => platform ?? AppPlatform.current;

  @override
  bool get canScheduleNatively => _platform.supportsScheduledNotifications;

  @override
  bool get needsInAppScheduler => _platform.needsInAppReminders;

  @override
  Future<void> initialise() => NotificationService.ensureInitialized();

  @override
  Future<bool> requestPermission() => NotificationService.requestPermission();

  @override
  Future<bool> areEnabled() => NotificationService.areEnabled();

  @override
  Future<void> replaceSchedule(List<PlannedNotification> items) async {
    // Scheduling on Linux throws inside the plugin; skip it rather than rely on
    // the service's catch-all, so the caller can show the in-app fallback.
    if (!canScheduleNatively) return;
    await NotificationService.reschedule(items);
  }
}

/// No notifications (web, unsupported platforms, tests).
class DisabledNotificationsPort implements NotificationsPort {
  const DisabledNotificationsPort();

  @override
  bool get canScheduleNatively => false;

  @override
  bool get needsInAppScheduler => false;

  @override
  Future<void> initialise() async {}

  @override
  Future<bool> requestPermission() async => false;

  @override
  Future<bool> areEnabled() async => false;

  @override
  Future<void> replaceSchedule(List<PlannedNotification> items) async {}
}
