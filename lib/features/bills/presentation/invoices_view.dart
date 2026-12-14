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
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';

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

/// Bills → Invoices segment (mobile): pick a customer and period, preview
/// their priced bills, issue an auto-numbered invoice, then print, share
/// or delete it. Mirrors the desktop Invoices workspace through the shared
/// [Statements] builders.
class InvoicesMobileView extends ConsumerStatefulWidget {
  const InvoicesMobileView({super.key});

  @override
  ConsumerState<InvoicesMobileView> createState() => _InvoicesMobileViewState();
}

class _InvoicesMobileViewState extends ConsumerState<InvoicesMobileView> {
  String? _customerId;
  _InvoicePeriod _period = _InvoicePeriod.month;
  DateTimeRange? _customRange;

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

  Future<void> _pickCustomer(List<Customer> billable) async {
    Haptics.tap();
    final picked = await showModalBottomSheet<Customer>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => _CustomerPickerSheet(customers: billable),
    );
    if (picked == null) return;
    setState(() => _customerId = picked.id);
  }

  void _create(Customer customer, List<Bill> bills, List<Invoice> existing) {
    final draft = _draft(
      customer,
      bills,
      existing,
      id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
    )!;
    if (draft.lines.isEmpty) {
      Haptics.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No priced bills for ${customer.name} in this period yet.',
          ),
        ),
      );
      return;
    }
    Haptics.success();
    ref.read(invoicesProvider.notifier).add(draft);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invoice ${draft.number} issued · '
          '${Money.format(draft.subtotalPaise)} for ${customer.name}.',
        ),
      ),
    );
  }

  Widget _fact(String label, String value, {Color? tone}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: Space.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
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

    return ListView(
      padding: const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.md, 120),
      children: [
        InkWell(
          borderRadius: BorderRadius.circular(Radii.md),
          onTap: billable.isEmpty ? null : () => _pickCustomer(billable),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.md,
              vertical: Space.sm,
            ),
            decoration: BoxDecoration(
              color: scheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: scheme.outlineVariant),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(
                    customer?.name ?? 'Select customer',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: customer == null
                          ? FontWeight.normal
                          : FontWeight.w700,
                      color: customer == null
                          ? scheme.onSurfaceVariant
                          : scheme.onSurface,
                    ),
                  ),
                ),
                Icon(Icons.expand_more_rounded, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
        ),
        const SizedBox(height: Space.sm),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final preset in _InvoicePeriod.values) ...[
                ChoiceChip(
                  label: Text(
                    preset == _InvoicePeriod.custom
                        ? _customLabel
                        : preset.label,
                  ),
                  selected: _period == preset,
                  onSelected: (_) {
                    Haptics.tap();
                    if (preset == _InvoicePeriod.custom) {
                      _pickCustom();
                    } else {
                      setState(() => _period = preset);
                    }
                  },
                ),
                const SizedBox(width: Space.xs),
              ],
            ],
          ),
        ),
        if (preview != null) ...[
          const SizedBox(height: Space.md),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Preview · ${customer!.name}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: Space.sm),
                _fact('Priced bills', '${preview.billCount}'),
                _fact('Subtotal', Money.format(preview.subtotalPaise)),
                _fact('Paid so far', Money.format(previewPaid ?? 0)),
                _fact(
                  'Due',
                  Money.format(preview.subtotalPaise - (previewPaid ?? 0)),
                  tone: preview.subtotalPaise - (previewPaid ?? 0) > 0
                      ? scheme.error
                      : null,
                ),
                if (preview.excludedPendingCount > 0)
                  _fact(
                    'Amount-pending excluded',
                    '${preview.excludedPendingCount}',
                    tone: scheme.error,
                  ),
                const SizedBox(height: Space.xs),
                FilledButton.icon(
                  onPressed: () => _create(customer, bills, invoices),
                  icon: const Icon(Icons.add_rounded, size: 18),
                  label: const Text('Create invoice'),
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: Space.lg),
        if (invoices.isEmpty)
          const EmptyState(
            title: 'No invoices yet',
            message:
                'Select a customer and period above, then create the '
                'first invoice — its number and lines freeze at issue.',
            icon: Icons.description_outlined,
          )
        else
          for (final invoice in invoices) ...[
            AppCard(
              child: InkWell(
                borderRadius: BorderRadius.circular(Radii.md),
                onTap: () => showInvoiceDetailSheet(context, ref, invoice),
                child: Padding(
                  padding: const EdgeInsets.all(Space.xs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              invoice.number,
                              style: theme.textTheme.titleSmall,
                            ),
                          ),
                          Text(
                            Money.format(invoice.subtotalPaise),
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${invoice.customerName} · '
                        '${Dates.date(invoice.fromDate)} – ${Dates.date(invoice.toDate)} · '
                        '${invoice.billCount} bill${invoice.billCount == 1 ? '' : 's'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.sm),
          ],
      ],
    );
  }
}

/// Searchable customer list for the invoice picker.
class _CustomerPickerSheet extends StatefulWidget {
  const _CustomerPickerSheet({required this.customers});

  final List<Customer> customers;

  @override
  State<_CustomerPickerSheet> createState() => _CustomerPickerSheetState();
}

class _CustomerPickerSheetState extends State<_CustomerPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final term = _query.trim().toLowerCase();
    final visible = term.isEmpty
        ? widget.customers
        : widget.customers
              .where(
                (c) =>
                    c.name.toLowerCase().contains(term) ||
                    c.phone.contains(term),
              )
              .toList();
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Space.md,
        Space.md,
        Space.md,
        MediaQuery.viewInsetsOf(context).bottom + Space.md,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Select customer', style: theme.textTheme.titleLarge),
          const SizedBox(height: Space.md),
          TextField(
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Search name or phone',
              prefixIcon: Icon(Icons.search_rounded),
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
          const SizedBox(height: Space.sm),
          Flexible(
            child: visible.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(Space.lg),
                    child: Text('No customers match.'),
                  )
                : ListView(
                    shrinkWrap: true,
                    children: [
                      for (final customer in visible)
                        ListTile(
                          leading: CustomerAvatar(
                            name: customer.name,
                            customer: customer,
                            size: 38,
                          ),
                          title: Text(customer.name),
                          subtitle: Text(
                            [
                              customer.phone,
                              customer.city,
                            ].where((s) => s.isNotEmpty).join(' · '),
                          ),
                          onTap: () => Navigator.of(context).pop(customer),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// Invoice detail sheet (mobile): frozen lines with Print / Share / Delete.
Future<void> showInvoiceDetailSheet(
  BuildContext context,
  WidgetRef ref,
  Invoice invoice,
) async {
  final setup = ref.read(setupControllerProvider);
  final messenger = ScaffoldMessenger.of(context);
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      final theme = Theme.of(context);
      final scheme = theme.colorScheme;
      final paidTotal = invoice.lines.fold<int>(
        0,
        (sum, line) => sum + line.paidPaise,
      );
      return Padding(
        padding: const EdgeInsets.fromLTRB(
          Space.md,
          Space.md,
          Space.md,
          Space.xl,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(invoice.number, style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                '${invoice.customerName} · ${Dates.date(invoice.fromDate)} – ${Dates.date(invoice.toDate)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              for (final line in invoice.lines)
                Padding(
                  padding: const EdgeInsets.only(bottom: Space.xs),
                  child: Row(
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
                        ),
                      ),
                    ],
                  ),
                ),
              const Divider(height: Space.lg),
              Row(
                children: [
                  Expanded(
                    child: Text('Subtotal', style: theme.textTheme.titleSmall),
                  ),
                  Text(
                    Money.format(invoice.subtotalPaise),
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                'Paid ${Money.format(paidTotal)} · '
                'Due ${Money.format(invoice.subtotalPaise - paidTotal)}'
                '${invoice.excludedPendingCount > 0 ? ' · ${invoice.excludedPendingCount} amount-pending excluded' : ''}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        Haptics.tap();
                        try {
                          await Printing.layoutPdf(
                            onLayout: (_) => BillPdf.buildInvoice(
                              invoice: invoice,
                              businessName: setup.businessName,
                              branchLine: setup.pdfBranchLine,
                            ),
                          );
                        } catch (_) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Could not open printing.'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.print_outlined, size: 18),
                      label: const Text('Print'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        Haptics.tap();
                        try {
                          await Printing.sharePdf(
                            bytes: await BillPdf.buildInvoice(
                              invoice: invoice,
                              businessName: setup.businessName,
                              branchLine: setup.pdfBranchLine,
                            ),
                            filename: '${invoice.number}.pdf',
                          );
                        } catch (_) {
                          messenger.showSnackBar(
                            const SnackBar(
                              content: Text('Could not share the invoice PDF.'),
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.ios_share_rounded, size: 18),
                      label: const Text('Share PDF'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: Space.xs),
              TextButton.icon(
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: sheetContext,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete invoice?'),
                      content: Text(
                        'Delete invoice ${invoice.number} for '
                        '${invoice.customerName}? The number will not '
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
                  if (sheetContext.mounted) {
                    Navigator.of(sheetContext).pop();
                  }
                  messenger.showSnackBar(
                    const SnackBar(content: Text('Invoice deleted.')),
                  );
                },
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: null,
                ),
                label: const Text('Delete invoice'),
              ),
            ],
          ),
        ),
      );
    },
  );
}
