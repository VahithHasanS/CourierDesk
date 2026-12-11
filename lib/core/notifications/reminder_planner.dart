import 'package:intl/intl.dart';

import '../demo/insights.dart';
import '../demo/models.dart';
import '../preferences/app_preferences.dart';
import '../utils/money.dart';

/// One notification the engine will schedule on-device.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.scheduledAt,
    required this.payload,
  });

  final int id;
  final String title;
  final String body;
  final DateTime scheduledAt;
  final String payload;
}

/// Pure scheduling rules for local reminders (P15-04). Kept free of platform
/// APIs so every rule is unit-testable; [NotificationService] only turns the
/// plan into real Android notifications.
abstract final class ReminderPlanner {
  static final _dateFormat = DateFormat('dd MMM yyyy');

  static List<PlannedNotification> plan({
    required List<Bill> bills,
    required List<Complaint> complaints,
    required ReminderPreferences prefs,
    required DateTime now,
  }) {
    final out = <PlannedNotification>[];

    if (prefs.dueReminders) {
      for (final bill in bills) {
        if (bill.duePaise <= 0) continue;
        final when = _futureOrTomorrow(
          _at(bill.bookingDate.add(const Duration(days: 7)), 9),
          now,
        );
        out.add(
          PlannedNotification(
            id: _stableId('due:${bill.id}', 100000),
            title: 'Payment due — ${bill.billNo}',
            body:
                '${bill.fromName} owes ${Money.format(bill.duePaise)} '
                '(booked ${_dateFormat.format(bill.bookingDate)}).',
            scheduledAt: when,
            payload: 'due:${bill.id}',
          ),
        );
      }
    }

    if (prefs.followUps) {
      for (final complaint in complaints) {
        if (complaint.status == ComplaintStatus.resolved) continue;
        final due = complaint.followUpAt;
        if (due == null) continue;
        out.add(
          PlannedNotification(
            id: _stableId('follow:${complaint.id}', 300000),
            title: 'Follow up: ${complaint.customerName}',
            body:
                '${complaint.category} — ${complaint.description}'
                '${complaint.billNo == null ? '' : ' (${complaint.billNo})'}',
            scheduledAt: _futureOrTomorrow(_at(due, 9), now),
            payload: 'complaint:${complaint.id}',
          ),
        );
      }
    }

    if (prefs.weeklySummary) {
      final weekStart = Insights.startOfWeek(now);
      final weekBills = bills
          .where(
            (b) =>
                !b.bookingDate.isBefore(weekStart) &&
                b.bookingDate.isBefore(weekStart.add(const Duration(days: 7))),
          )
          .toList();
      final gross = weekBills.fold<int>(0, (s, b) => s + b.actualPaise);
      final dueTotal = bills.fold<int>(0, (s, b) => s + b.duePaise);
      out.add(
        PlannedNotification(
          id: _stableId('weekly-summary', 500000),
          title: 'Your week at PC-4',
          body:
              '${weekBills.length} bills booked (${Money.format(gross)}), '
              '${Money.format(dueTotal)} still due. Time to settle.',
          scheduledAt: _nextWeekday(now, DateTime.monday, 9),
          payload: 'weekly-summary',
        ),
      );
    }

    if (prefs.backupNudge) {
      out.add(
        PlannedNotification(
          id: _stableId('backup-nudge', 700000),
          title: 'Time for a backup',
          body:
              'Export a backup file from Settings → Backup and import '
              'so this week\'s records are safe.',
          scheduledAt: _nextWeekday(now, DateTime.sunday, 10),
          payload: 'backup-nudge',
        ),
      );
    }

    final scheduled = [
      for (final n in out)
        PlannedNotification(
          id: n.id,
          title: n.title,
          body: n.body,
          scheduledAt: prefs.quietHours
              ? applyQuietHours(n.scheduledAt)
              : n.scheduledAt,
          payload: n.payload,
        ),
    ]..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return scheduled;
  }

  /// Quiet hours 21:00–08:00: evening times move to next 08:00, early-morning
  /// times move to 08:00 the same day.
  static DateTime applyQuietHours(DateTime time) {
    if (time.hour >= 21) {
      return DateTime(time.year, time.month, time.day + 1, 8);
    }
    if (time.hour < 8) {
      return DateTime(time.year, time.month, time.day, 8);
    }
    return time;
  }

  static DateTime _at(DateTime d, int hour) =>
      DateTime(d.year, d.month, d.day, hour);

  static DateTime _futureOrTomorrow(DateTime candidate, DateTime now) {
    if (candidate.isAfter(now)) return candidate;
    return _at(now.add(const Duration(days: 1)), candidate.hour);
  }

  static DateTime _nextWeekday(DateTime now, int weekday, int hour) {
    final delta = (weekday - now.weekday) % 7;
    var candidate = _at(now.add(Duration(days: delta)), hour);
    if (!candidate.isAfter(now)) {
      candidate = candidate.add(const Duration(days: 7));
    }
    return candidate;
  }

  /// Deterministic-ish id from a seed string (ids must stay stable across
  /// reschedules so cancel+replan replaces the same notifications).
  static int _stableId(String seed, int base) {
    var hash = base;
    for (final unit in seed.codeUnits) {
      hash = (hash * 31 + unit) & 0x7fffffff;
    }
    return hash;
  }
}
