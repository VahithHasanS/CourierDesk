import 'package:flutter/material.dart';

import '../../../core/demo/models.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/desktop/desktop_stats_strip.dart';

/// Aggregated customer-book totals behind the desktop Customers stats strip.
///
/// Computed over the current filter scope (account + only-dues + booked-in
/// range; search text never moves it, matching the Bills strip rule).
/// [averageDuePaise] is a statistic, not ledger money: outstanding spread
/// over the customers who owe, rounded to the nearest paise.
class CustomersStats {
  const CustomersStats({
    required this.customerCount,
    required this.withDuesCount,
    required this.creditCount,
    required this.bookings,
    required this.outstandingPaise,
    required this.averageDuePaise,
  });

  factory CustomersStats.fromCustomers(List<Customer> customers) {
    var withDues = 0;
    var credit = 0;
    var bookings = 0;
    var outstanding = 0;
    for (final customer in customers) {
      if (customer.outstandingPaise > 0) withDues++;
      if (customer.account == 'CREDIT') credit++;
      bookings += customer.billCount;
      outstanding += customer.outstandingPaise;
    }
    return CustomersStats(
      customerCount: customers.length,
      withDuesCount: withDues,
      creditCount: credit,
      bookings: bookings,
      outstandingPaise: outstanding,
      averageDuePaise: withDues == 0 ? 0 : (outstanding / withDues).round(),
    );
  }

  final int customerCount;
  final int withDuesCount;
  final int creditCount;
  final int bookings;
  final int outstandingPaise;
  final int averageDuePaise;

  String get semanticsSummary =>
      '$customerCount customers, $withDuesCount with dues, '
      '$creditCount credit accounts, $bookings bookings, '
      '${Money.format(outstandingPaise)} outstanding, '
      '${Money.format(averageDuePaise)} average due';
}

/// One divided row of customer-book figures above the Customers grid.
class CustomersStatsStrip extends StatelessWidget {
  const CustomersStatsStrip({super.key, required this.stats});

  final CustomersStats stats;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DesktopStatsStrip(
      cardStyle: true,
      semanticsLabel:
          'Customer totals for this account, dues and booked-in filter: '
          '${stats.semanticsSummary}',
      cells: [
        DesktopStatCellData(
          label: 'Customers',
          value: '${stats.customerCount}',
        ),
        DesktopStatCellData(
          label: 'With dues',
          value: '${stats.withDuesCount}',
          valueColor: stats.withDuesCount > 0 ? scheme.error : null,
        ),
        DesktopStatCellData(label: 'Credit a/c', value: '${stats.creditCount}'),
        DesktopStatCellData(label: 'Bookings', value: '${stats.bookings}'),
        DesktopStatCellData(
          label: 'Outstanding',
          value: Money.format(stats.outstandingPaise),
          valueColor: stats.outstandingPaise > 0 ? scheme.error : null,
        ),
        DesktopStatCellData(
          label: 'Avg due',
          value: Money.format(stats.averageDuePaise),
        ),
      ],
    );
  }
}
