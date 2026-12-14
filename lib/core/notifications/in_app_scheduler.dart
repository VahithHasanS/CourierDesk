import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../demo/demo_providers.dart';
import '../platform/app_platform.dart';
import '../providers/app_providers.dart';
import 'notification_service.dart';
import 'reminder_planner.dart';

/// The reminders the planner would schedule right now.
final plannedRemindersProvider = Provider<List<PlannedNotification>>((ref) {
  return ReminderPlanner.plan(
    bills: ref.watch(billsProvider),
    complaints: ref.watch(complaintsProvider),
    prefs: ref.watch(appPreferencesProvider).loadReminderPreferences(),
    now: DateTime.now(),
  );
});

/// How long after its scheduled time an in-app reminder may still fire (the
/// app may have been closed or busy).
const inAppReminderWindow = Duration(minutes: 5);

/// The reminders that should fire now: due, inside the window, not already
/// fired this session and not older than the last recorded firing.
List<PlannedNotification> dueInAppReminders({
  required List<PlannedNotification> planned,
  required DateTime now,
  required Set<int> firedIds,
  DateTime? lastFiredAt,
  Duration window = inAppReminderWindow,
}) {
  final earliest = now.subtract(window);
  return planned
      .where(
        (item) =>
            !item.scheduledAt.isAfter(now) &&
            item.scheduledAt.isAfter(earliest) &&
            !firedIds.contains(item.id) &&
            (lastFiredAt == null || item.scheduledAt.isAfter(lastFiredAt)),
      )
      .toList();
}

/// Fires due reminders while the app is open on platforms whose OS cannot
/// schedule them (Linux desktop). Android and Windows schedule natively.
///
/// The planner already moves reminders out of quiet hours, so firing only at
/// or after the planned time honours them.
class InAppReminderHost extends ConsumerStatefulWidget {
  const InAppReminderHost({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<InAppReminderHost> createState() => _InAppReminderHostState();
}

class _InAppReminderHostState extends ConsumerState<InAppReminderHost> {
  static const _tick = Duration(seconds: 30);

  Timer? _timer;
  final Set<int> _firedIds = {};

  @override
  void initState() {
    super.initState();
    if (!AppPlatform.current.needsInAppReminders) return;
    unawaited(_run());
    _timer = Timer.periodic(_tick, (_) => _run());
  }

  Future<void> _run() async {
    final prefs = ref.read(appPreferencesProvider);
    final planned = ref.read(plannedRemindersProvider);
    final now = DateTime.now();
    final due = dueInAppReminders(
      planned: planned,
      now: now,
      firedIds: _firedIds,
      lastFiredAt: prefs.reminderFiredAt,
    );
    if (due.isEmpty) return;
    for (final item in due) {
      _firedIds.add(item.id);
      await NotificationService.showNow(item);
    }
    await prefs.setReminderFiredAt(now);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
