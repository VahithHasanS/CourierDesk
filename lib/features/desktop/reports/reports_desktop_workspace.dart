import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';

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
          bill.toName,
          bill.source,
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
    final scheme = theme.colorScheme;
    final range = _range();
    // The chart strip grows with the text, but the table keeps its share.
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 1.6);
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
    final drill = _drill;
    final drillBills = drill == null
        ? scoped
        : scoped
              .where((bill) => _matchesDrill(bill, drill.group, drill.key))
              .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.md,
            Space.sm,
            Space.md,
            Space.sm,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reports',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                        Text(
                          '$_periodLabel · ${metrics.billCount} bills · '
                          '${Money.format(metrics.grossPaise)} booked · '
                          '${Money.format(metrics.expensesPaise)} expenses',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () => _exportCsv(drillBills),
                    icon: const Icon(Icons.table_view_outlined, size: 16),
                    label: const Text('Export CSV'),
                  ),
                  const SizedBox(width: Space.xxs),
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
              ),
              const SizedBox(height: Space.sm),
              Wrap(
                spacing: Space.xxs,
                runSpacing: Space.xxs,
                children: [
                  for (final period in [
                    _Period.today,
                    _Period.week,
                    _Period.month,
                    _Period.year,
                  ])
                    _Chip(
                      label: period.label,
                      selected: _period == period,
                      onTap: () => setState(() {
                        _period = period;
                        _drill = null;
                      }),
                    ),
                  _Chip(
                    label: _period == _Period.custom && _customRange != null
                        ? '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}'
                        : 'Custom…',
                    selected: _period == _Period.custom,
                    onTap: _pickCustom,
                  ),
                ],
              ),
            ],
          ),
        ),
        Divider(height: 1, color: scheme.outlineVariant),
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
                      SizedBox(
                        height: 210 * scale,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: Space.md,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _Breakdown(
                                title: 'Booked by',
                                slices: sources,
                                selected: _drill?.group == 'source'
                                    ? _drill?.key
                                    : null,
                                onSelect: (key) => setState(
                                  () => _drill = (group: 'source', key: key),
                                ),
                              ),
                              const SizedBox(width: Space.sm),
                              _Breakdown(
                                title: 'Account type',
                                slices: accounts,
                                selected: _drill?.group == 'account'
                                    ? _drill?.key
                                    : null,
                                onSelect: (key) => setState(
                                  () => _drill = (group: 'account', key: key),
                                ),
                              ),
                              const SizedBox(width: Space.sm),
                              _Breakdown(
                                title: 'Payment method',
                                slices: methods,
                                selected: _drill?.group == 'method'
                                    ? _drill?.key
                                    : null,
                                onSelect: (key) => setState(
                                  () => _drill = (group: 'method', key: key),
                                ),
                              ),
                            ],
                          ),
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
                      sortKey: (bill) => bill.toName,
                      cell: (context, bill) => Text(bill.toName),
                    ),
                    DesktopGridColumn(
                      id: 'source',
                      label: 'Source',
                      width: 100,
                      sortKey: (bill) => bill.source,
                      cell: (context, bill) => Text(bill.source),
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
      width: 168,
      padding: const EdgeInsets.all(Space.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: scheme.onSurfaceVariant),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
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
      width: 260,
      padding: const EdgeInsets.all(Space.sm),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: scheme.outlineVariant),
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
                    child: Row(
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

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.pill),
      child: Container(
        height: 32,
        padding: const EdgeInsets.symmetric(horizontal: Space.sm),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.7)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.pill),
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
          ),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? scheme.onPrimaryContainer : scheme.onSurface,
          ),
        ),
      ),
    );
  }
}
