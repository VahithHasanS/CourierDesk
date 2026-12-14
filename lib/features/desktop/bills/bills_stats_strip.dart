import 'package:flutter/material.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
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
/// the figures stay comparable while filtering. The strip is a quiet panel
/// in the same family as the grid and batch bar — no new chrome language.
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);

    final cells = <Widget>[
      _StatCell(label: 'Bills', value: '${stats.billCount}'),
      _StatCell(label: 'Bookings', value: '${stats.bookings}'),
      _StatCell(label: 'Gross', value: Money.format(stats.grossPaise)),
      _StatCell(label: 'Collected', value: Money.format(stats.collectedPaise)),
      _StatCell(
        label: 'Due',
        value: Money.format(stats.duePaise),
        valueColor: stats.duePaise > 0 ? scheme.error : null,
      ),
      if (showDocuments)
        _StatCell(
          label: 'Documents done',
          value: '${stats.documentsDone}/${stats.documentsTotal}',
        ),
      if (stats.amountPendingCount > 0)
        _StatCell(
          label: 'Amt pending',
          value: '${stats.amountPendingCount}',
          valueColor: scheme.error,
        ),
    ];

    return Semantics(
      container: true,
      label:
          'Bill totals for this kind, date and source: '
          '${stats.semanticsSummary}',
      child: ExcludeSemantics(
        child: Container(
          margin: const EdgeInsets.fromLTRB(
            Space.sm,
            Space.md,
            Space.sm,
            Space.xs,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: Space.md,
            vertical: Space.sm,
          ),
          decoration: BoxDecoration(
            color: desktop.panelSurface,
            borderRadius: BorderRadius.circular(Radii.md),
            border: Border.all(color: desktop.panelBorder),
          ),
          child: Row(
            children: [
              for (var i = 0; i < cells.length; i++) ...[
                if (i > 0)
                  VerticalDivider(
                    width: Space.lg,
                    thickness: 1,
                    color: desktop.panelBorder,
                  ),
                Expanded(child: cells[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// One figure in the strip: value over a muted label, scaling down inside
/// its column so nothing overflows at 900 px or text scale 2.0.
class _StatCell extends StatelessWidget {
  const _StatCell({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            maxLines: 1,
            style: theme.textTheme.titleSmall?.copyWith(
              color: valueColor ?? scheme.onSurface,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
