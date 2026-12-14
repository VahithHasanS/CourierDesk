import 'package:flutter/material.dart';

import '../../../core/widgets/desktop/desktop_stats_strip.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/money.dart';

/// Aggregated bill totals behind the desktop Bills stats strip.
///
/// The aggregation mirrors the mobile strip (`_BillsStatsStrip` in
/// `bills_screen.dart`) exactly, so desktop and phone always agree:
/// bookings count documents (a bulk bill contributes its quantity),
/// collected sums every bill's paid amount, and gross/due only include
/// priced bills — amount-pending bills count towards bookings but never
/// towards money.
class BillsStats {
  const BillsStats({
    required this.billCount,
    required this.bookings,
    required this.grossPaise,
    required this.collectedPaise,
    required this.duePaise,
    required this.amountPendingCount,
    required this.documentsDone,
    required this.documentsTotal,
  });

  factory BillsStats.fromBills(
    List<Bill> bills, {
    Map<String, int> doneByBill = const {},
  }) {
    var bookings = 0;
    var gross = 0;
    var collected = 0;
    var due = 0;
    var pending = 0;
    var documentsDone = 0;
    var documentsTotal = 0;
    for (final bill in bills) {
      bookings += bill.bookingCount;
      collected += bill.paidPaise;
      if (bill.actualKnown) {
        gross += bill.actualPaise;
        due += bill.duePaise;
      } else {
        pending++;
      }
      if (bill.isBulk) {
        documentsTotal += bill.quantity;
        final done = doneByBill[bill.id] ?? 0;
        documentsDone += done > bill.quantity ? bill.quantity : done;
      }
    }
    return BillsStats(
      billCount: bills.length,
      bookings: bookings,
      grossPaise: gross,
      collectedPaise: collected,
      duePaise: due,
      amountPendingCount: pending,
      documentsDone: documentsDone,
      documentsTotal: documentsTotal,
    );
  }

  final int billCount;

  /// Documents booked: small bills count 1, bulk bills their quantity.
  final int bookings;
  final int grossPaise;
  final int collectedPaise;
  final int duePaise;

  /// Priced-out bills still waiting for their actual amount.
  final int amountPendingCount;

  /// Bulk documents completed out of [documentsTotal] (bulk scope only).
  final int documentsDone;
  final int documentsTotal;

  String get semanticsSummary {
    final parts = <String>[
      '$billCount bills',
      '$bookings bookings',
      '${Money.format(grossPaise)} gross',
      '${Money.format(collectedPaise)} collected',
      '${Money.format(duePaise)} due',
    ];
    if (documentsTotal > 0) {
      final percent = documentsTotal == 0
          ? 0
          : (documentsDone * 100 / documentsTotal).round();
      parts.add(
        '$documentsDone of $documentsTotal documents completed ($percent%)',
      );
    }
    if (amountPendingCount > 0) {
      parts.add('$amountPendingCount amount pending');
    }
    return parts.join(', ');
  }
}

/// One divided row of headline totals for the current Bills kind.
///
/// Scope is the same as mobile: kind + date range + booked-by. Search text
/// and the payment/bulk chips narrow the grid below, never this strip, so
/// the figures stay comparable while filtering. Rendering is the shared
/// [DesktopStatsStrip]; this widget only maps [BillsStats] to cells.
class BillsStatsStrip extends StatelessWidget {
  const BillsStatsStrip({
    super.key,
    required this.stats,
    this.showDocuments = false,
  });

  final BillsStats stats;

  /// Bulk tab only: appends the documents-done cell.
  final bool showDocuments;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DesktopStatsStrip(
      semanticsLabel:
          'Bill totals for this kind, date and source: '
          '${stats.semanticsSummary}',
      cells: [
        DesktopStatCellData(label: 'Bills', value: '${stats.billCount}'),
        DesktopStatCellData(label: 'Bookings', value: '${stats.bookings}'),
        DesktopStatCellData(
          label: 'Gross',
          value: Money.format(stats.grossPaise),
        ),
        DesktopStatCellData(
          label: 'Collected',
          value: Money.format(stats.collectedPaise),
        ),
        DesktopStatCellData(
          label: 'Due',
          value: Money.format(stats.duePaise),
          valueColor: stats.duePaise > 0 ? scheme.error : null,
        ),
        if (showDocuments)
          DesktopStatCellData(
            label: 'Documents done',
            value: '${stats.documentsDone}/${stats.documentsTotal}',
          ),
        if (stats.amountPendingCount > 0)
          DesktopStatCellData(
            label: 'Amt pending',
            value: '${stats.amountPendingCount}',
            valueColor: scheme.error,
          ),
      ],
    );
  }
}
