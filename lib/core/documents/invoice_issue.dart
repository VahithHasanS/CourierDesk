import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/app_tokens.dart';
import '../demo/demo_providers.dart';
import '../demo/models.dart';
import '../demo/statements.dart';
import '../utils/date_formatters.dart';
import '../utils/display_case.dart';
import '../utils/haptics.dart';
import '../utils/money.dart';

/// Period presets shared by the mobile Invoices segment, the desktop Invoices
/// workspace and the customer profile's "Invoice" action. "Daily" is the
/// Today preset; Custom picks any inclusive date range.
enum InvoicePeriod { today, month, last30, year, custom }

extension InvoicePeriodLabel on InvoicePeriod {
  String get label => switch (this) {
    InvoicePeriod.today => 'Today',
    InvoicePeriod.month => 'This month',
    InvoicePeriod.last30 => 'Last 30 days',
    InvoicePeriod.year => 'This year',
    InvoicePeriod.custom => 'Custom…',
  };
}

({DateTime from, DateTime to}) invoiceRange(
  InvoicePeriod preset,
  DateTimeRange? custom,
  DateTime now,
) {
  final today = DateTime(now.year, now.month, now.day);
  return switch (preset) {
    InvoicePeriod.today => (from: today, to: today),
    InvoicePeriod.month => (
      from: DateTime(now.year, now.month, 1),
      to: DateTime(now.year, now.month + 1, 0),
    ),
    InvoicePeriod.last30 => (
      from: today.subtract(const Duration(days: 29)),
      to: today,
    ),
    InvoicePeriod.year => (
      from: DateTime(now.year),
      to: DateTime(now.year, 12, 31),
    ),
    InvoicePeriod.custom =>
      custom == null
          ? (from: today, to: today)
          : (from: custom.start, to: custom.end),
  };
}

/// Every customer is selectable for an invoice — including customers with no
/// bills yet — because bills can also be linked by sender name. The picker no
/// longer hides customers that were booked by typing a name instead of choosing
/// from the customer book.
List<Customer> invoiceCustomers(List<Customer> customers) {
  return [...customers]..sort(
    (a, b) =>
        a.name.trim().toLowerCase().compareTo(b.name.trim().toLowerCase()),
  );
}

Invoice? buildInvoiceDraft(
  Customer customer,
  List<Bill> bills,
  List<Invoice> existing, {
  required InvoicePeriod period,
  DateTimeRange? customRange,
  required String id,
  DateTime? now,
}) {
  final instant = now ?? DateTime.now();
  final range = invoiceRange(period, customRange, instant);
  return Statements.buildInvoice(
    id: id,
    number: Statements.nextInvoiceNumber(existing, instant),
    customer: customer,
    bills: bills,
    from: range.from,
    toInclusive: range.to,
    createdAt: instant,
  );
}

/// Issues an invoice for [customer] with the chosen period and reports the
/// outcome through a snackbar. Returns the created invoice, or null when no
/// priced bills exist in the period (no empty invoice is ever created).
Invoice? issueInvoice(
  BuildContext context,
  WidgetRef ref,
  Customer customer, {
  InvoicePeriod period = InvoicePeriod.today,
  DateTimeRange? customRange,
}) {
  final bills = ref.read(billsProvider);
  final existing = ref.read(invoicesProvider);
  final draft = buildInvoiceDraft(
    customer,
    bills,
    existing,
    period: period,
    customRange: customRange,
    id: 'inv-${DateTime.now().microsecondsSinceEpoch}',
  );
  if (draft == null || draft.lines.isEmpty) {
    Haptics.warning();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'No priced bills for ${displayUpper(customer.name)} '
          'in this period yet.',
        ),
      ),
    );
    return null;
  }
  ref.read(invoicesProvider.notifier).add(draft);
  Haptics.success();
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        'Invoice ${draft.number} issued · '
        '${Money.format(draft.subtotalPaise)} for '
        '${displayUpper(customer.name)}.',
      ),
    ),
  );
  return draft;
}

/// Period chooser + preview + issue, opened from the customer profile screen
/// (both mobile and desktop). Defaults to Today ("Daily invoice").
Future<void> showIssueInvoiceSheet(
  BuildContext context,
  WidgetRef ref,
  Customer customer,
) async {
  var period = InvoicePeriod.today;
  DateTimeRange? custom;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (sheetContext, setState) {
          final theme = Theme.of(sheetContext);
          final scheme = theme.colorScheme;
          final bills = ref.watch(billsProvider);
          final existing = ref.watch(invoicesProvider);
          final draft = buildInvoiceDraft(
            customer,
            bills,
            existing,
            period: period,
            customRange: custom,
            id: 'preview',
          );
          final paid = draft?.lines.fold<int>(
            0,
            (sum, line) => sum + line.paidPaise,
          );
          final customLabel = custom == null
              ? InvoicePeriod.custom.label
              : '${Dates.date(custom!.start)} – ${Dates.date(custom!.end)}';
          return Padding(
            padding: EdgeInsets.fromLTRB(
              Space.md,
              Space.sm,
              Space.md,
              MediaQuery.viewInsetsOf(sheetContext).bottom + Space.md,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Invoice · ${displayUpper(customer.name)}',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: Space.sm),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final preset in InvoicePeriod.values) ...[
                          ChoiceChip(
                            label: Text(
                              preset == InvoicePeriod.custom
                                  ? customLabel
                                  : preset.label,
                            ),
                            selected: period == preset,
                            onSelected: (_) async {
                              Haptics.tap();
                              if (preset == InvoicePeriod.custom) {
                                final picked = await showDateRangePicker(
                                  context: sheetContext,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime.now().add(
                                    const Duration(days: 1),
                                  ),
                                  initialDateRange: custom,
                                );
                                if (picked == null || !sheetContext.mounted) {
                                  return;
                                }
                                setState(() {
                                  custom = picked;
                                  period = InvoicePeriod.custom;
                                });
                              } else {
                                setState(() => period = preset);
                              }
                            },
                          ),
                          const SizedBox(width: Space.xs),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  if (draft != null) ...[
                    _PreviewFact('Priced bills', '${draft.billCount}'),
                    _PreviewFact('Subtotal', Money.format(draft.subtotalPaise)),
                    _PreviewFact('Paid so far', Money.format(paid ?? 0)),
                    _PreviewFact(
                      'Due',
                      Money.format(draft.subtotalPaise - (paid ?? 0)),
                      tone: draft.subtotalPaise - (paid ?? 0) > 0
                          ? scheme.error
                          : null,
                    ),
                    if (draft.excludedPendingCount > 0)
                      _PreviewFact(
                        'Amount-pending excluded',
                        '${draft.excludedPendingCount}',
                        tone: scheme.error,
                      ),
                  ],
                  if (draft == null || draft.lines.isEmpty) ...[
                    Text(
                      'No priced bills for ${displayUpper(customer.name)} '
                      'in this period yet.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: Space.md),
                  ],
                  FilledButton.icon(
                    onPressed: () {
                      final created = issueInvoice(
                        sheetContext,
                        ref,
                        customer,
                        period: period,
                        customRange: custom,
                      );
                      if (created != null) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Create invoice'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 50),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

class _PreviewFact extends StatelessWidget {
  const _PreviewFact(this.label, this.value, {this.tone});

  final String label;
  final String value;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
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
}
