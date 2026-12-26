import 'package:flutter/material.dart';

import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/widgets/desktop/desktop_stats_strip.dart';

/// Follow-up caption for a complaint row: `Today` when due today,
/// `Overdue Nd` once the date has passed, otherwise the plain date.
String complaintFollowUpLabel(DateTime followUpAt, {DateTime? asOf}) {
  final now = asOf ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final due = DateTime(followUpAt.year, followUpAt.month, followUpAt.day);
  if (due.isBefore(today)) {
    return 'Overdue ${today.difference(due).inDays}d';
  }
  if (due.isAtSameMomentAs(today)) return 'Today';
  return Dates.date(followUpAt);
}

/// Whether [followUpAt] is due today or overdue (date-only comparison).
bool complaintFollowUpDue(DateTime followUpAt, {DateTime? asOf}) {
  final now = asOf ?? DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final due = DateTime(followUpAt.year, followUpAt.month, followUpAt.day);
  return !due.isAfter(today);
}

/// Complaint-book totals behind the desktop Complaints strip.
///
/// Scope is every complaint (the status chips' scope): search and the
/// active status filter narrow the grid only, never these figures.
class ComplaintsStats {
  const ComplaintsStats({
    required this.total,
    required this.open,
    required this.followUpDue,
    required this.highPriorityOpen,
    required this.loggedThisMonth,
  });

  factory ComplaintsStats.fromComplaints(
    List<Complaint> complaints, {
    DateTime? asOf,
  }) {
    final now = asOf ?? DateTime.now();
    var open = 0;
    var due = 0;
    var high = 0;
    var thisMonth = 0;
    for (final complaint in complaints) {
      final unresolved = complaint.status != ComplaintStatus.resolved;
      if (unresolved) {
        open++;
        if (complaint.priority == ComplaintPriority.high) high++;
        final followUp = complaint.followUpAt;
        if (followUp != null && complaintFollowUpDue(followUp, asOf: now)) {
          due++;
        }
      }
      if (complaint.createdAt.year == now.year &&
          complaint.createdAt.month == now.month) {
        thisMonth++;
      }
    }
    return ComplaintsStats(
      total: complaints.length,
      open: open,
      followUpDue: due,
      highPriorityOpen: high,
      loggedThisMonth: thisMonth,
    );
  }

  final int total;

  /// Not yet resolved (open + in progress).
  final int open;

  /// Unresolved follow-ups due today or overdue.
  final int followUpDue;
  final int highPriorityOpen;
  final int loggedThisMonth;

  String get semanticsSummary =>
      '$total total, $open open, $followUpDue follow-ups due, '
      '$highPriorityOpen high priority, $loggedThisMonth logged this month';
}

/// One divided row of complaint-book figures above the grid.
class ComplaintsStatsStrip extends StatelessWidget {
  const ComplaintsStatsStrip({super.key, required this.stats});

  final ComplaintsStats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DesktopStatsStrip(
      semanticsLabel: 'Complaints: ${stats.semanticsSummary}',
      cells: [
        DesktopStatCellData(label: 'Total', value: '${stats.total}'),
        DesktopStatCellData(
          label: 'Open',
          value: '${stats.open}',
          highlight: stats.open > 0,
        ),
        DesktopStatCellData(
          label: 'Follow-up due',
          value: '${stats.followUpDue}',
          valueColor: stats.followUpDue > 0 ? scheme.error : null,
        ),
        DesktopStatCellData(
          label: 'High priority',
          value: '${stats.highPriorityOpen}',
          valueColor: stats.highPriorityOpen > 0 ? scheme.error : null,
        ),
        DesktopStatCellData(
          label: 'Logged this month',
          value: '${stats.loggedThisMonth}',
        ),
      ],
    );
  }
}
