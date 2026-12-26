import 'dart:convert';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/desktop_breakdown_panel.dart';
import '../../../core/widgets/desktop/desktop_filter_chip.dart';
import '../../../core/widgets/desktop/desktop_workspace_header.dart';

/// Period of the desktop report (the mobile enum has no custom range).
enum _Period {
  today('Today'),
  week('This week'),
  month('This month'),
  year('This year'),
  custom('Custom…');

  const _Period(this.label);

  final String label;
}

/// Desktop Reports workspace: a wide period-scoped report with KPI cards,
/// tappable breakdowns that drill the bill table down, and CSV/PDF export.
///
/// Every number comes from [Insights], the same source the mobile Reports and
/// Home use, so the two can never disagree.
class ReportsDesktopWorkspace extends ConsumerStatefulWidget {
  const ReportsDesktopWorkspace({super.key});

  @override
  ConsumerState<ReportsDesktopWorkspace> createState() =>
      _ReportsDesktopWorkspaceState();
}

class _ReportsDesktopWorkspaceState
    extends ConsumerState<ReportsDesktopWorkspace> {
  _Period _period = _Period.month;
  DateTimeRange? _customRange;

  /// Active drill-down: which breakdown and which slice key.
  ({String group, String key})? _drill;

  ({DateTime from, DateTime to}) _range() {
    if (_period == _Period.custom && _customRange != null) {
      return (
        from: DateTime(
          _customRange!.start.year,
          _customRange!.start.month,
          _customRange!.start.day,
        ),
        to: _customRange!.end.add(const Duration(days: 1)),
      );
    }
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return switch (_period) {
      _Period.today => (from: today, to: today.add(const Duration(days: 1))),
      _Period.week => (
        from: today.subtract(const Duration(days: 6)),
        to: today.add(const Duration(days: 1)),
      ),
      _Period.month => (
        from: DateTime(now.year, now.month),
        to: DateTime(now.year, now.month + 1),
      ),
      _Period.year => (from: DateTime(now.year), to: DateTime(now.year + 1)),
      _Period.custom => (
        from: today.subtract(const Duration(days: 29)),
        to: today.add(const Duration(days: 1)),
      ),
    };
  }

  String get _periodLabel {
    final range = _range();
    return '${Dates.date(range.from)} – '
        '${Dates.date(range.to.subtract(const Duration(days: 1)))}';
  }

  Future<void> _pickCustom() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _customRange,
    );
    if (range == null) return;
    setState(() {
      _customRange = range;
      _period = _Period.custom;
    });
  }

  bool _matchesDrill(Bill bill, String group, String key) {
    return switch (group) {
      'source' => bill.source == key,
      'account' => bill.account == key,
      'method' => bill.paymentMethod == key,
      _ => true,
    };
  }

  Future<void> _exportCsv(List<Bill> bills) async {
    String cell(Object? value) {
      final text = '$value';
      final needsQuotes =
          text.contains(',') || text.contains('"') || text.contains('\n');
      return needsQuotes ? '"${text.replaceAll('"', '""')}"' : text;
    }

    final rows = <List<Object?>>[
      [
        'Bill no',
        'Date',
        'Customer',
        'Source',
        'Account',
        'Method',
        'Amount',
        'Paid',
        'Due',
      ],
      for (final bill in bills)
        [
          bill.billNo,
          Dates.date(bill.bookingDate),
          displayUpper(bill.toName),
          displayUpper(bill.source),
          bill.account,
          bill.paymentMethod,
          (bill.actualPaise / 100).toStringAsFixed(2),
          (bill.paidPaise / 100).toStringAsFixed(2),
          (bill.duePaise / 100).toStringAsFixed(2),
        ],
    ];
    final csv = rows.map((row) => row.map(cell).join(',')).join('\n');
    final stamp = DateTime.now()
        .toIso8601String()
        .split('T')
        .first
        .replaceAll('-', '');
    final result = await ref
        .read(fileSaveServiceProvider)
        .saveBytes(
          suggestedFileName: 'courierdesk_report_$stamp.csv',
          bytes: utf8.encode(csv),
          mimeType: 'text/csv',
          dialogTitle: 'Export report',
        );
    if (!mounted || !result.saved) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text('Exported to ${result.location}.')),
      );
  }

  Future<void> _print({
    required BusinessMetrics metrics,
    required List<BreakdownSlice> sources,
    required List<BreakdownSlice> accounts,
    required List<BreakdownSlice> methods,
    required List<Bill> bills,
  }) async {
    final setup = ref.read(setupControllerProvider);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildReport(
          businessName: setup.businessName,
          title: 'Business report',
          periodLabel: _periodLabel,
          metrics: metrics,
          sourceSlices: sources,
          accountSlices: accounts,
          paymentSlices: methods,
          bills: bills,
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Could not open printing.')),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final range = _range();
    final all = ref.watch(billsProvider);
    final expenses = ref.watch(expensesProvider);
    final scoped = all
        .where(
          (bill) =>
              !bill.bookingDate.isBefore(range.from) &&
              bill.bookingDate.isBefore(range.to),
        )
        .toList();
    final metrics = Insights.compute(
      bills: all,
      expenses: expenses,
      from: range.from,
      to: range.to,
      commissionRateBp: ref.read(setupControllerProvider).commissionRateBp,
    );
    final sources = Insights.sourceSlices(scoped);
    final accounts = Insights.accountSlices(scoped);
    final payments = ref.watch(paymentsProvider);
    final methods = Insights.paymentMethodSlices(
      payments,
      from: range.from,
      to: range.to,
    );
    // Mobile-parity visuals: daily trend (same day-count mapping as the
    // phone), dues aging as of the period end, and top owing customers.
    final trend = Insights.dailyTrend(
      scoped,
      days: switch (_period) {
        _Period.today || _Period.week => 7,
        _Period.month => 14,
        _Period.year => 12,
        _Period.custom => 14,
      },
    );
    final agingEntries = [
      for (final bucket in Insights.aging(
        all,
        asOf: range.to,
      ).where((b) => b.amountPaise > 0))
        DesktopBreakdownEntry(
          label: bucket.label,
          amountPaise: bucket.amountPaise,
        ),
    ];
    final owing = Insights.topCustomers(ref.watch(customersProvider))
        .where((c) => c.outstandingPaise > 0)
        .toList();
    final drill = _drill;
    final drillBills = drill == null
        ? scoped
        : scoped
              .where((bill) => _matchesDrill(bill, drill.group, drill.key))
              .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopWorkspaceHeader(
          title: 'Reports',
          subtitle:
              '$_periodLabel · ${metrics.billCount} bills · '
              '${Money.format(metrics.grossPaise)} booked · '
              '${Money.format(metrics.expensesPaise)} expenses',
          actions: [
            TextButton.icon(
              onPressed: () => _exportCsv(drillBills),
              icon: const Icon(Icons.table_view_outlined, size: 16),
              label: const Text('Export CSV'),
            ),
            FilledButton.tonalIcon(
              onPressed: () => _print(
                metrics: metrics,
                sources: sources,
                accounts: accounts,
                methods: methods,
                bills: scoped,
              ),
              icon: const Icon(Icons.print_outlined, size: 16),
              label: const Text('Print report'),
            ),
          ],
          toolbar: Wrap(
            spacing: Space.xxs,
            runSpacing: Space.xxs,
            children: [
              for (final period in [
                _Period.today,
                _Period.week,
                _Period.month,
                _Period.year,
              ])
                DesktopFilterChip(
                  label: period.label,
                  selected: _period == period,
                  onTap: () => setState(() {
                    _period = period;
                    _drill = null;
                  }),
                ),
              DesktopFilterChip(
                label: _period == _Period.custom && _customRange != null
                    ? '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}'
                    : 'Custom…',
                selected: _period == _Period.custom,
                onTap: _pickCustom,
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(Space.md),
                        child: Wrap(
                          spacing: Space.xs,
                          runSpacing: Space.xs,
                          children: [
                            _Kpi(
                              label: 'Bookings',
                              value: '${metrics.bookingCount}',
                              icon: Icons.receipt_long_outlined,
                            ),
                            _Kpi(
                              label: 'Gross booked',
                              value: Money.format(metrics.grossPaise),
                              icon: Icons.trending_up_rounded,
                            ),
                            _Kpi(
                              label: 'Collected',
                              value: Money.format(metrics.collectedPaise),
                              icon: Icons.payments_outlined,
                            ),
                            _Kpi(
                              label: 'Outstanding',
                              value: Money.format(metrics.outstandingPaise),
                              icon: Icons.schedule_rounded,
                            ),
                            _Kpi(
                              label: 'Commission',
                              value: Money.format(metrics.commissionPaise),
                              icon: Icons.percent_rounded,
                            ),
                            _Kpi(
                              label: 'Expenses',
                              value: Money.format(metrics.expensesPaise),
                              icon: Icons.receipt_outlined,
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          Space.md,
                          0,
                          Space.md,
                          Space.md,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _TrendPanel(points: trend),
                                ),
                                const SizedBox(width: Space.sm),
                                Expanded(
                                  flex: 2,
                                  child: DesktopBreakdownPanel(
                                    title: 'Dues aging',
                                    entries: agingEntries,
                                    margin: EdgeInsets.zero,
                                    borderRadius: Radii.lg,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: Space.sm),
                            LayoutBuilder(
                              builder: (context, constraints) {
                                final cols = constraints.maxWidth >= 1150
                                    ? 4
                                    : constraints.maxWidth >= 700
                                    ? 2
                                    : 1;
                                final cardWidth =
                                    (constraints.maxWidth -
                                        Space.sm * (cols - 1)) /
                                    cols;
                                final cards = [
                                  _Breakdown(
                                    title: 'Booked by',
                                    slices: sources,
                                    selected: _drill?.group == 'source'
                                        ? _drill?.key
                                        : null,
                                    onSelect: (key) => setState(
                                      () =>
                                          _drill = (group: 'source', key: key),
                                    ),
                                  ),
                                  _Breakdown(
                                    title: 'Account type',
                                    slices: accounts,
                                    selected: _drill?.group == 'account'
                                        ? _drill?.key
                                        : null,
                                    onSelect: (key) => setState(
                                      () =>
                                          _drill = (group: 'account', key: key),
                                    ),
                                  ),
                                  _Breakdown(
                                    title: 'Payment method',
                                    slices: methods,
                                    selected: _drill?.group == 'method'
                                        ? _drill?.key
                                        : null,
                                    onSelect: (key) => setState(
                                      () =>
                                          _drill = (group: 'method', key: key),
                                    ),
                                  ),
                                  _TopOwingCard(customers: owing),
                                ];
                                return Wrap(
                                  spacing: Space.sm,
                                  runSpacing: Space.sm,
                                  children: [
                                    for (final card in cards)
                                      SizedBox(width: cardWidth, child: card),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Space.xs),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.md),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        drill == null
                            ? '${drillBills.length} bills in this period'
                            : 'Drill-down · ${drill.group == 'source'
                                  ? 'Booked by'
                                  : drill.group == 'account'
                                  ? 'Account type'
                                  : 'Payment method'}: ${drill.key} · ${drillBills.length} bills',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (drill != null)
                      TextButton(
                        onPressed: () => setState(() => _drill = null),
                        child: const Text('Clear drill-down'),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: DesktopDataGrid<Bill>(
                  storageKey: 'reports-bills',
                  rows: drillBills,
                  rowKey: (bill) => bill.id,
                  columns: [
                    DesktopGridColumn(
                      id: 'billNo',
                      label: 'Bill no',
                      width: 130,
                      sortKey: (bill) => bill.billNo,
                      cell: (context, bill) => Text(bill.billNo),
                    ),
                    DesktopGridColumn(
                      id: 'date',
                      label: 'Date',
                      width: 110,
                      sortKey: (bill) => bill.bookingDate,
                      cell: (context, bill) =>
                          Text(Dates.date(bill.bookingDate)),
                    ),
                    DesktopGridColumn(
                      id: 'customer',
                      label: 'Customer',
                      width: 160,
                      sortKey: (bill) => displayUpper(bill.toName),
                      cell: (context, bill) => Text(
                        bill.toName.isEmpty ? '—' : displayUpper(bill.toName),
                      ),
                    ),
                    DesktopGridColumn(
                      id: 'source',
                      label: 'Source',
                      width: 100,
                      sortKey: (bill) => displayUpper(bill.source),
                      cell: (context, bill) => Text(displayUpper(bill.source)),
                    ),
                    DesktopGridColumn(
                      id: 'account',
                      label: 'Account',
                      width: 90,
                      sortKey: (bill) => bill.account,
                      cell: (context, bill) => Text(bill.account),
                    ),
                    DesktopGridColumn(
                      id: 'amount',
                      label: 'Amount',
                      width: 110,
                      numeric: true,
                      sortKey: (bill) => bill.actualPaise,
                      cell: (context, bill) =>
                          Text(Money.format(bill.actualPaise)),
                    ),
                    DesktopGridColumn(
                      id: 'due',
                      label: 'Due',
                      width: 110,
                      numeric: true,
                      sortKey: (bill) => bill.duePaise,
                      cell: (context, bill) =>
                          Text(Money.format(bill.duePaise)),
                    ),
                  ],
                  emptyTitle: 'No bills in this period',
                  emptyMessage: 'Pick another period or clear the drill-down.',
                  emptyIcon: Icons.insights_outlined,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: 176,
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: DesktopTheme.of(context).sheetSurface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: context.palette.outlineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(icon, size: 14, color: scheme.primary),
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.3,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  const _Breakdown({
    required this.title,
    required this.slices,
    required this.selected,
    required this.onSelect,
  });

  final String title;
  final List<BreakdownSlice> slices;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.palette;
    final palette = <Color>[
      scheme.primary,
      colors.success,
      colors.info,
      colors.warning,
      colors.danger,
      scheme.onSurfaceVariant,
    ];
    final total = slices.fold<int>(0, (sum, s) => sum + s.amountPaise);
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: DesktopTheme.of(context).sheetSurface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: context.palette.outlineSoft),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            if (slices.isEmpty)
              Text(
                'No data in this period.',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              )
            else
              for (final (index, slice) in slices.take(5).indexed)
                InkWell(
                  key: ValueKey('breakdown-$title-${slice.label}'),
                  onTap: () => onSelect(slice.label),
                  borderRadius: BorderRadius.circular(Radii.sm),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: selected == slice.label
                          ? scheme.primaryContainer.withValues(alpha: 0.6)
                          : null,
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: palette[index % palette.length],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                slice.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall,
                              ),
                            ),
                            Text(
                              total > 0
                                  ? Money.format(slice.amountPaise)
                                  : '${slice.count}',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: scheme.onSurfaceVariant,
                                fontFeatures: const [
                                  FontFeature.tabularFigures(),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Padding(
                          padding: const EdgeInsets.only(left: 14),
                          child: Row(
                            children: [
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: total == 0
                                      ? 0
                                      : slice.amountPaise / total,
                                  minHeight: 4,
                                  borderRadius: BorderRadius.circular(
                                    Radii.pill,
                                  ),
                                  backgroundColor:
                                      scheme.surfaceContainerHighest,
                                  color: palette[index % palette.length],
                                ),
                              ),
                              const SizedBox(width: Space.xs),
                              Text(
                                total > 0
                                    ? '${slice.count} booking${slice.count == 1 ? '' : 's'} · ${(slice.amountPaise * 100 / total).round()}%'
                                    : '${slice.count} booking${slice.count == 1 ? '' : 's'}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                  fontSize: 10,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}

/// Daily booked-value bar chart (mobile parity): the same
/// [Insights.dailyTrend] points and day-count mapping as the phone, in a
/// desktop card. One semantics summary speaks the figures; the chart
/// itself is excluded.
class _TrendPanel extends StatelessWidget {
  const _TrendPanel({required this.points});

  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final max = points.fold<int>(
      1,
      (m, p) => p.valuePaise > m ? p.valuePaise : m,
    );
    final total = points.fold<int>(0, (sum, p) => sum + p.valuePaise);
    final peak = points.where((p) => p.valuePaise == max).firstOrNull;
    return Semantics(
      container: true,
      label:
          'Daily bookings chart: total ${Money.format(total)} over '
          '${points.length} days'
          '${peak == null ? '' : ', highest ${Money.format(max)} on ${peak.label}'}',
      child: ExcludeSemantics(
        child: Container(
          padding: const EdgeInsets.all(Space.md),
          decoration: BoxDecoration(
            color: DesktopTheme.of(context).sheetSurface,
            borderRadius: BorderRadius.circular(Radii.lg),
            border: Border.all(color: scheme.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Daily bookings',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    Money.format(total),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.sm),
              SizedBox(
                height: 150,
                child: BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: max.toDouble(),
                    borderData: FlBorderData(show: false),
                    gridData: FlGridData(
                      drawVerticalLine: false,
                      horizontalInterval: max / 3,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: scheme.outlineVariant,
                        strokeWidth: 0.5,
                      ),
                    ),
                    titlesData: FlTitlesData(
                      topTitles: const AxisTitles(),
                      rightTitles: const AxisTitles(),
                      leftTitles: const AxisTitles(),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 18,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();
                            if (index < 0 || index >= points.length) {
                              return const SizedBox.shrink();
                            }
                            if (index.isOdd) return const SizedBox.shrink();
                            return Text(
                              points[index].label,
                              style: theme.textTheme.labelSmall?.copyWith(
                                fontSize: 9,
                                color: scheme.onSurfaceVariant,
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    barTouchData: BarTouchData(
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                            BarTooltipItem(
                              Money.format(rod.toY.round()),
                              theme.textTheme.labelSmall!.copyWith(
                                color: scheme.onSurface,
                              ),
                            ),
                      ),
                    ),
                    barGroups: [
                      for (var i = 0; i < points.length; i++)
                        BarChartGroupData(
                          x: i,
                          barRods: [
                            BarChartRodData(
                              toY: points[i].valuePaise.toDouble(),
                              width: 14,
                              color: scheme.primary,
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(3),
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Top owing customers (mobile parity via [Insights.topCustomers]):
/// ranked dues list; tapping a row opens the customer on desktop too.
class _TopOwingCard extends StatelessWidget {
  const _TopOwingCard({required this.customers});

  /// Already filtered to customers with dues, highest first.
  final List<Customer> customers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: DesktopTheme.of(context).sheetSurface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Top owing customers',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Space.xs),
          if (customers.isEmpty)
            Text(
              'No customer dues. Every account is settled.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          else
            for (final (index, customer) in customers.indexed)
              InkWell(
                borderRadius: BorderRadius.circular(Radii.sm),
                onTap: () => context.push('/customers/${customer.id}'),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 5,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 22,
                        height: 22,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: scheme.primaryContainer.withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${index + 1}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: scheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: Text(
                          customer.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        Money.format(customer.outstandingPaise),
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.error,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
