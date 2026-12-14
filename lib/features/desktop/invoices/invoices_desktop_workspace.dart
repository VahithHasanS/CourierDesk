import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/demo/statements.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/desktop/data_grid/desktop_data_grid.dart';
import '../../../core/widgets/desktop/desktop_filter_chip.dart';
import '../../../core/widgets/desktop/desktop_filter_menu_button.dart';
import '../../../core/widgets/desktop/desktop_stats_strip.dart';
import '../../../core/widgets/desktop/desktop_workspace_header.dart';
import '../../../core/widgets/desktop/master_detail_scaffold.dart';

enum _InvoicePeriod { month, last30, year, custom }

extension _InvoicePeriodLabel on _InvoicePeriod {
  String get label => switch (this) {
    _InvoicePeriod.month => 'This month',
    _InvoicePeriod.last30 => 'Last 30 days',
    _InvoicePeriod.year => 'This year',
    _InvoicePeriod.custom => 'Custom…',
  };
}

({DateTime from, DateTime to}) _invoiceRange(
  _InvoicePeriod preset,
  DateTimeRange? custom,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  return switch (preset) {
    _InvoicePeriod.month => (
      from: DateTime(now.year, now.month, 1),
      to: DateTime(now.year, now.month + 1, 0),
    ),
    _InvoicePeriod.last30 => (
      from: today.subtract(const Duration(days: 29)),
      to: today,
    ),
    _InvoicePeriod.year => (
      from: DateTime(now.year),
      to: DateTime(now.year, 12, 31),
    ),
    _InvoicePeriod.custom =>
      custom == null
          ? (from: DateTime(now.year, now.month, 1), to: today)
          : (from: custom.start, to: custom.end),
  };
}

/// Desktop Invoices workspace: pick a customer and period, preview their
/// priced bills, issue an auto-numbered invoice (lines frozen at issue),
/// then print or delete it. Amount-pending bills are excluded and counted.
class InvoicesDesktopWorkspace extends ConsumerStatefulWidget {
  const InvoicesDesktopWorkspace({super.key});

  @override
  ConsumerState<InvoicesDesktopWorkspace> createState() =>
      _InvoicesDesktopWorkspaceState();
}

class _InvoicesDesktopWorkspaceState
    extends ConsumerState<InvoicesDesktopWorkspace> {
  String? _customerId;
  _InvoicePeriod _period = _InvoicePeriod.month;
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
      _period = _InvoicePeriod.custom;
    });
  }

  String get _customLabel => _customRange == null
      ? _InvoicePeriod.custom.label
      : '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}';

  /// Customers who have at least one bill (the only ones an invoice can
  /// be issued for), newest bookers first by name for a stable menu.
  List<Customer> _billableCustomers(
    List<Customer> customers,
    List<Bill> bills,
  ) {
    final withBills = {for (final bill in bills) bill.customerId};
    return [
      for (final customer in customers)
        if (withBills.contains(customer.id)) customer,
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  Invoice? _draft(
    Customer customer,
    List<Bill> bills,
    List<Invoice> existing, {
    required String id,
  }) {
    final range = _invoiceRange(_period, _customRange, DateTime.now());
    return Statements.buildInvoice(
      id: id,
      number: Statements.nextInvoiceNumber(existing, DateTime.now()),
      customer: customer,
      bills: bills,
      from: range.from,
      toInclusive: range.to,
      createdAt: DateTime.now(),
    );
  }

  void _create(Customer customer, List<Bill> bills, List<Invoice> existing) {
    final draft = _draft(
      customer,
      bills,
      existing,
      id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
    )!;
    if (draft.lines.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No priced bills for ${customer.name} in this period yet.',
          ),
        ),
      );
      return;
    }
    ref.read(invoicesProvider.notifier).add(draft);
    setState(() => _selectedId = draft.id);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invoice ${draft.number} issued · '
          '${Money.format(draft.subtotalPaise)} for ${customer.name}.',
        ),
      ),
    );
  }

  Future<void> _print(Invoice invoice) async {
    final setup = ref.read(setupControllerProvider);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildInvoice(
          invoice: invoice,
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

  Future<void> _confirmDelete(Invoice invoice) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete invoice?'),
        content: Text(
          'Delete invoice ${invoice.number} for ${invoice.customerName} '
          '(${Money.format(invoice.subtotalPaise)})? The number will not '
          'be reused.',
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
    ref.read(invoicesProvider.notifier).remove(invoice.id);
    if (_selectedId == invoice.id) setState(() => _selectedId = null);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bills = ref.watch(billsProvider);
    final customers = ref.watch(customersProvider);
    final invoices = ref.watch(invoicesProvider);
    final billable = _billableCustomers(customers, bills);
    final customer = _customerId == null
        ? null
        : billable.where((c) => c.id == _customerId).firstOrNull;
    final preview = customer == null
        ? null
        : _draft(customer, bills, invoices, id: 'preview');
    final previewPaid = preview?.lines.fold<int>(
      0,
      (sum, line) => sum + line.paidPaise,
    );
    final selected = _selectedId == null
        ? null
        : invoices.where((i) => i.id == _selectedId).firstOrNull;
    final billedTotal = invoices.fold<int>(
      0,
      (sum, invoice) => sum + invoice.subtotalPaise,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DesktopWorkspaceHeader(
          title: 'Invoices',
          subtitle:
              '${invoices.length} issued · ${Money.format(billedTotal)} billed',
          actions: [
            FilledButton.icon(
              onPressed: customer == null
                  ? null
                  : () => _create(customer, bills, invoices),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Create invoice'),
            ),
          ],
          toolbar: Wrap(
            spacing: Space.xs,
            runSpacing: Space.xs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DesktopFilterMenuButton(
                icon: Icons.person_outline_rounded,
                label: customer?.name ?? 'Select customer',
                active: customer != null,
                onSelected: (id) => setState(() => _customerId = id),
                items: [for (final c in billable) (c.id, c.name, null)],
                onClear: customer == null
                    ? null
                    : () => setState(() => _customerId = null),
              ),
              for (final preset in _InvoicePeriod.values)
                DesktopFilterChip(
                  label: preset == _InvoicePeriod.custom
                      ? _customLabel
                      : preset.label,
                  selected: _period == preset,
                  onTap: () {
                    if (preset == _InvoicePeriod.custom) {
                      _pickCustom();
                    } else {
                      setState(() => _period = preset);
                    }
                  },
                ),
            ],
          ),
        ),
        if (preview != null)
          DesktopStatsStrip(
            semanticsLabel:
                'Preview for ${customer!.name}: ${preview.billCount} priced '
                'bills totalling ${Money.format(preview.subtotalPaise)}, '
                '${preview.excludedPendingCount} amount pending excluded. '
                'Nothing is issued until you create the invoice.',
            cells: [
              DesktopStatCellData(
                label: 'Priced bills',
                value: '${preview.billCount}',
              ),
              DesktopStatCellData(
                label: 'Subtotal',
                value: Money.format(preview.subtotalPaise),
              ),
              DesktopStatCellData(
                label: 'Paid so far',
                value: Money.format(previewPaid ?? 0),
              ),
              DesktopStatCellData(
                label: 'Due',
                value: Money.format(preview.subtotalPaise - (previewPaid ?? 0)),
                valueColor: preview.subtotalPaise - (previewPaid ?? 0) > 0
                    ? scheme.error
                    : null,
              ),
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
            storageKey: 'invoices-workspace',
            masterMin: 560,
            masterMax: 900,
            masterInitial: 800,
            detailMin: 360,
            master: DesktopDataGrid<Invoice>(
              storageKey: 'invoices',
              rows: invoices,
              rowKey: (i) => i.id,
              selectedKeys: _selectedId == null ? const {} : {_selectedId!},
              onSelectionChanged: (keys) {
                setState(() => _selectedId = keys.isEmpty ? null : keys.last);
              },
              actions: [
                DesktopGridAction(
                  id: 'print',
                  label: 'Print invoice',
                  icon: Icons.print_outlined,
                  onRun: (context, invoice) => _print(invoice),
                ),
                DesktopGridAction(
                  id: 'delete',
                  label: 'Delete invoice',
                  icon: Icons.delete_outline_rounded,
                  onRun: (context, invoice) => _confirmDelete(invoice),
                ),
              ],
              columns: [
                DesktopGridColumn(
                  id: 'number',
                  label: 'Invoice no',
                  width: 140,
                  minWidth: 128,
                  sortKey: (i) => i.number,
                  cell: (context, i) => Text(i.number),
                ),
                DesktopGridColumn(
                  id: 'customer',
                  label: 'Customer',
                  width: 160,
                  minWidth: 112,
                  sortKey: (i) => i.customerName,
                  cell: (context, i) => Text(i.customerName),
                ),
                DesktopGridColumn(
                  id: 'period',
                  label: 'Period',
                  width: 180,
                  minWidth: 160,
                  sortKey: (i) => i.fromDate,
                  cell: (context, i) => Text(
                    '${Dates.date(i.fromDate)} – ${Dates.date(i.toDate)}',
                  ),
                ),
                DesktopGridColumn(
                  id: 'amount',
                  label: 'Amount',
                  width: 110,
                  numeric: true,
                  sortKey: (i) => i.subtotalPaise,
                  cell: (context, i) => Text(Money.format(i.subtotalPaise)),
                ),
                DesktopGridColumn(
                  id: 'bills',
                  label: 'Bills',
                  width: 76,
                  numeric: true,
                  sortKey: (i) => i.billCount,
                  cell: (context, i) => Text('${i.billCount}'),
                ),
                DesktopGridColumn(
                  id: 'excluded',
                  label: 'Excl.',
                  width: 76,
                  numeric: true,
                  sortKey: (i) => i.excludedPendingCount,
                  cell: (context, i) => Text('${i.excludedPendingCount}'),
                ),
                DesktopGridColumn(
                  id: 'issued',
                  label: 'Issued',
                  width: 120,
                  sortKey: (i) => i.createdAt,
                  cell: (context, i) => Text(Dates.date(i.createdAt)),
                ),
              ],
              emptyTitle: 'No invoices yet',
              emptyMessage:
                  'Select a customer and period above, then create the '
                  'first invoice — its number and lines freeze at issue.',
              emptyIcon: Icons.description_outlined,
            ),
            detail: selected == null
                ? null
                : _InvoiceDetail(
                    invoice: selected,
                    onPrint: () => _print(selected),
                    onDelete: () => _confirmDelete(selected),
                  ),
            detailPlaceholder: const _SelectInvoice(),
          ),
        ),
      ],
    );
  }
}

class _SelectInvoice extends StatelessWidget {
  const _SelectInvoice();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.description_outlined,
            size: 32,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: Space.sm),
          Text('Select an invoice', style: theme.textTheme.titleSmall),
          Text(
            'Pick an issued invoice to see its lines, print or delete it.',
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

class _InvoiceDetail extends StatelessWidget {
  const _InvoiceDetail({
    required this.invoice,
    required this.onPrint,
    required this.onDelete,
  });

  final Invoice invoice;
  final VoidCallback onPrint;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final paidTotal = invoice.lines.fold<int>(
      0,
      (sum, line) => sum + line.paidPaise,
    );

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
            invoice.number,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${invoice.customerName} · ${Dates.date(invoice.fromDate)} – ${Dates.date(invoice.toDate)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.md),
          fact('Subtotal', Money.format(invoice.subtotalPaise)),
          fact('Paid so far', Money.format(paidTotal)),
          fact(
            'Due',
            Money.format(invoice.subtotalPaise - paidTotal),
            tone: invoice.subtotalPaise > paidTotal ? scheme.error : null,
          ),
          fact('Amount-pending excluded', '${invoice.excludedPendingCount}'),
          fact('Issued', Dates.date(invoice.createdAt)),
          const SizedBox(height: Space.md),
          Text(
            'Lines',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: Space.xs),
          for (final line in invoice.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${line.billNo} · ${line.toName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${Dates.date(line.date)} · ${line.toCity}'
                          '${line.paidPaise > 0 ? ' · paid ${Money.format(line.paidPaise)}' : ''}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    Money.format(line.actualPaise),
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: Space.md),
          Row(
            children: [
              FilledButton.icon(
                onPressed: onPrint,
                icon: const Icon(Icons.print_outlined, size: 16),
                label: const Text('Print invoice'),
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
