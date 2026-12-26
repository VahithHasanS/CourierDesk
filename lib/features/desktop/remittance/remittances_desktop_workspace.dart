import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/desktop/ledger_page.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/demo/statements.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/desktop_filter_chip.dart';
import '../../../core/widgets/desktop/desktop_stats_strip.dart';
import '../../../core/widgets/desktop/desktop_workspace_header.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';

enum _RemitPeriod { today, week, month, custom }

extension _RemitPeriodLabel on _RemitPeriod {
  String get label => switch (this) {
    _RemitPeriod.today => 'Today',
    _RemitPeriod.week => 'This week',
    _RemitPeriod.month => 'This month',
    _RemitPeriod.custom => 'Custom…',
  };
}

({DateTime from, DateTime to}) _periodRange(
  _RemitPeriod preset,
  DateTimeRange? custom,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  return switch (preset) {
    _RemitPeriod.today => (from: today, to: today),
    _RemitPeriod.week => (
      from: Insights.startOfWeek(now),
      to: Insights.startOfWeek(now).add(const Duration(days: 6)),
    ),
    _RemitPeriod.month => (
      from: DateTime(now.year, now.month, 1),
      to: DateTime(now.year, now.month + 1, 0),
    ),
    _RemitPeriod.custom =>
      custom == null
          ? (from: DateTime(now.year, now.month, 1), to: today)
          : (from: custom.start, to: custom.end),
  };
}

/// Desktop Remittance workspace: preview a period's courier payable live,
/// save it as an immutable statement, print it, and keep the history.
/// Amount-pending bills are excluded from every figure and counted
/// separately (see [Statements.buildRemittance]).
class RemittancesDesktopWorkspace extends ConsumerStatefulWidget {
  const RemittancesDesktopWorkspace({super.key});

  @override
  ConsumerState<RemittancesDesktopWorkspace> createState() =>
      _RemittancesDesktopWorkspaceState();
}

class _RemittancesDesktopWorkspaceState
    extends ConsumerState<RemittancesDesktopWorkspace> {
  _RemitPeriod _period = _RemitPeriod.week;
  DateTimeRange? _customRange;
  String? _selectedId;

  Future<void> _pickCustom() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _customRange,
    );
    if (range == null) return;
    setState(() {
      _customRange = range;
      _period = _RemitPeriod.custom;
    });
  }

  String get _customLabel => _customRange == null
      ? _RemitPeriod.custom.label
      : '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}';

  Remittance _preview(List<Bill> bills, int? rateBp) {
    final range = _periodRange(_period, _customRange, DateTime.now());
    return Statements.buildRemittance(
      id: 'preview',
      bills: bills,
      from: range.from,
      toInclusive: range.to,
      commissionRateBp: rateBp,
      createdAt: DateTime.now(),
    );
  }

  void _create(List<Bill> bills, int? rateBp) {
    final range = _periodRange(_period, _customRange, DateTime.now());
    final draft = Statements.buildRemittance(
      id: 'rem-${DateTime.now().microsecondsSinceEpoch}',
      bills: bills,
      from: range.from,
      toInclusive: range.to,
      commissionRateBp: rateBp,
      createdAt: DateTime.now(),
    );
    if (draft.billCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No priced bills in this period to remit yet.'),
        ),
      );
      return;
    }
    ref.read(remittancesProvider.notifier).add(draft);
    setState(() => _selectedId = draft.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Remittance saved · payable ${Money.format(draft.payablePaise)} '
          'for ${Dates.date(draft.periodStart)} – ${Dates.date(draft.periodEnd)}.',
        ),
      ),
    );
  }

  Future<void> _print(Remittance remittance) async {
    final setup = ref.read(setupControllerProvider);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildRemittanceStatement(
          remittance: remittance,
          businessName: setup.businessName,
        ),
      );
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open printing.')));
    }
  }

  Future<void> _confirmDelete(Remittance remittance) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete remittance?'),
        content: Text(
          'Delete the statement for '
          '${Dates.date(remittance.periodStart)} – ${Dates.date(remittance.periodEnd)} '
          '(payable ${Money.format(remittance.payablePaise)})? '
          'This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    ref.read(remittancesProvider.notifier).remove(remittance.id);
    if (_selectedId == remittance.id) setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bills = ref.watch(billsProvider);
    final setup = ref.watch(setupControllerProvider);
    final statements = ref.watch(remittancesProvider);
    final preview = _preview(bills, setup.commissionRateBp);
    final recordedPayable = statements.fold<int>(
      0,
      (sum, r) => sum + r.payablePaise,
    );
    final selected = _selectedId == null
        ? null
        : statements.where((r) => r.id == _selectedId).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopWorkspaceHeader(
          title: 'Remittance',
          subtitle:
              '${statements.length} statement${statements.length == 1 ? '' : 's'} · '
              '${Money.format(recordedPayable)} payable recorded',
          actions: [
            FilledButton.icon(
              onPressed: () => _create(bills, setup.commissionRateBp),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create statement'),
            ),
          ],
          toolbar: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final preset in _RemitPeriod.values)
                DesktopFilterChip(
                  label: preset == _RemitPeriod.custom
                      ? _customLabel
                      : preset.label,
                  selected: _period == preset,
                  onTap: () {
                    if (preset == _RemitPeriod.custom) {
                      _pickCustom();
                    } else {
                      setState(() => _period = preset);
                    }
                  },
                ),
            ],
          ),
        ),
        DesktopStatsStrip(
          semanticsLabel:
              'Preview for ${Dates.date(preview.periodStart)} – '
              '${Dates.date(preview.periodEnd)}: booked '
              '${Money.format(preview.grossPaise)}, commission '
              '${Money.format(preview.commissionPaise)}, payable '
              '${Money.format(preview.payablePaise)}, '
              '${preview.billCount} bills, '
              '${preview.excludedPendingCount} amount pending excluded. '
              'Nothing is saved until you create the statement.',
          cells: [
            DesktopStatCellData(
              label: 'Booked value',
              value: Money.format(preview.grossPaise),
            ),
            DesktopStatCellData(
              label: 'Commission',
              value: Money.format(preview.commissionPaise),
              valueColor: scheme.primary,
            ),
            DesktopStatCellData(
              label: 'Payable',
              value: Money.format(preview.payablePaise),
              valueColor: scheme.error,
            ),
            DesktopStatCellData(label: 'Bills', value: '${preview.billCount}'),
            DesktopStatCellData(
              label: 'Amt pending',
              value: '${preview.excludedPendingCount}',
              valueColor: preview.excludedPendingCount > 0
                  ? scheme.error
                  : null,
            ),
          ],
        ),
        Expanded(
          child: MasterDetailScaffold(
            storageKey: 'remittance-workspace',
            masterMin: 560,
            masterMax: 900,
            masterInitial: 800,
            detailMin: 360,
            master: DesktopDataGrid<Remittance>(
              storageKey: 'remittances',
              rows: statements,
              rowKey: (r) => r.id,
              selectedKeys: _selectedId == null ? const {} : {_selectedId!},
              onSelectionChanged: (keys) {
                setState(() => _selectedId = keys.isEmpty ? null : keys.last);
              },
              actions: [
                DesktopGridAction(
                  id: 'print',
                  label: 'Print statement',
                  icon: Icons.print_outlined,
                  onRun: (context, r) => _print(r),
                ),
                DesktopGridAction(
                  id: 'delete',
                  label: 'Delete statement',
                  icon: Icons.delete_outline_rounded,
                  onRun: (context, r) => _confirmDelete(r),
                ),
              ],
              columns: [
                DesktopGridColumn(
                  id: 'period',
                  label: 'Period',
                  width: 190,
                  minWidth: 170,
                  sortKey: (r) => r.periodStart,
                  cell: (context, r) => Text(
                    '${Dates.date(r.periodStart)} – ${Dates.date(r.periodEnd)}',
                  ),
                ),
                DesktopGridColumn(
                  id: 'gross',
                  label: 'Booked',
                  width: 110,
                  numeric: true,
                  sortKey: (r) => r.grossPaise,
                  cell: (context, r) => Text(Money.format(r.grossPaise)),
                ),
                DesktopGridColumn(
                  id: 'commission',
                  label: 'Commission',
                  width: 110,
                  numeric: true,
                  sortKey: (r) => r.commissionPaise,
                  cell: (context, r) => Text(Money.format(r.commissionPaise)),
                ),
                DesktopGridColumn(
                  id: 'payable',
                  label: 'Payable',
                  width: 120,
                  numeric: true,
                  sortKey: (r) => r.payablePaise,
                  cell: (context, r) => Text(
                    Money.format(r.payablePaise),
                    style: TextStyle(
                      color: scheme.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                DesktopGridColumn(
                  id: 'bills',
                  label: 'Bills',
                  width: 80,
                  numeric: true,
                  sortKey: (r) => r.billCount,
                  cell: (context, r) => Text('${r.billCount}'),
                ),
                DesktopGridColumn(
                  id: 'docs',
                  label: 'Docs',
                  width: 80,
                  numeric: true,
                  sortKey: (r) => r.bookingCount,
                  cell: (context, r) => Text('${r.bookingCount}'),
                ),
                DesktopGridColumn(
                  id: 'excluded',
                  label: 'Excl.',
                  width: 76,
                  numeric: true,
                  sortKey: (r) => r.excludedPendingCount,
                  cell: (context, r) => Text('${r.excludedPendingCount}'),
                ),
                DesktopGridColumn(
                  id: 'created',
                  label: 'Created',
                  width: 120,
                  sortKey: (r) => r.createdAt,
                  cell: (context, r) => Text(Dates.date(r.createdAt)),
                ),
              ],
              emptyTitle: 'No remittance statements yet',
              emptyMessage:
                  'Pick a period above and create the first statement — '
                  'its figures freeze at creation.',
              emptyIcon: Icons.price_check_outlined,
            ),
            detail: selected == null
                ? null
                : Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Space.md,
                      Space.md,
                      Space.md,
                      Space.sm,
                    ),
                    child: LedgerSheet(
                      padding: EdgeInsets.zero,
                      child: _RemittanceDetail(
                        remittance: selected,
                        onPrint: () => _print(selected),
                        onDelete: () => _confirmDelete(selected),
                      ),
                    ),
                  ),
            detailPlaceholder: const _SelectRemittance(),
          ),
        ),
      ],
    );
  }
}

class _SelectRemittance extends StatelessWidget {
  const _SelectRemittance();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.price_check_outlined,
            size: 32,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: Space.sm),
          Text('Select a statement', style: theme.textTheme.titleSmall),
          Text(
            'Pick a saved remittance to print or delete it.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RemittanceDetail extends StatelessWidget {
  const _RemittanceDetail({
    required this.remittance,
    required this.onPrint,
    required this.onDelete,
  });

  final Remittance remittance;
  final VoidCallback onPrint;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    Widget fact(String label, String value, {Color? tone}) => Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: tone,
            ),
          ),
        ],
      ),
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Remittance statement',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${Dates.date(remittance.periodStart)} – ${Dates.date(remittance.periodEnd)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.md),
          fact('Booked value', Money.format(remittance.grossPaise)),
          fact(
            'Commission retained',
            Money.format(remittance.commissionPaise),
            tone: scheme.primary,
          ),
          fact(
            'Payable to courier',
            Money.format(remittance.payablePaise),
            tone: scheme.error,
          ),
          fact('Bills', '${remittance.billCount}'),
          fact('Bookings (documents)', '${remittance.bookingCount}'),
          fact('Amount-pending excluded', '${remittance.excludedPendingCount}'),
          fact('Created', Dates.date(remittance.createdAt)),
          if (remittance.note.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(
              remittance.note,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
          const SizedBox(height: Space.md),
          Row(
            children: [
              FilledButton.icon(
                onPressed: onPrint,
                icon: const Icon(Icons.print_outlined, size: 16),
                label: const Text('Print statement'),
              ),
              const SizedBox(width: Space.xs),
              TextButton.icon(
                onPressed: onDelete,
                icon: const Icon(Icons.delete_outline_rounded, size: 16),
                label: const Text('Delete'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
