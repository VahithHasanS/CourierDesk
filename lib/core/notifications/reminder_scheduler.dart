import '../demo/models.dart';
import '../preferences/app_preferences.dart';
import 'notification_service.dart';
import 'reminder_planner.dart';

/// Re-plans local reminders from the current records and saved toggles.
///
/// Best effort on purpose: a reminder problem must never delay or break a
/// write. On platforms without native scheduling (Linux desktop) the port
/// skips the OS schedule; the in-app scheduler arrives in D4.
Future<void> rescheduleReminders(
  AppPreferences prefs,
  List<Bill> bills,
  List<Complaint> complaints,
) async {
  try {
    final planned = ReminderPlanner.plan(
      bills: bills,
      complaints: complaints,
      prefs: prefs.loadReminderPreferences(),
      now: DateTime.now(),
    );
    await NotificationService.reschedule(planned);
  } catch (_) {
    // Never block the caller (web has no notification engine).
  }
}
