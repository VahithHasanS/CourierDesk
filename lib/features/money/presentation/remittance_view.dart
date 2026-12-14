import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/demo/statements.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';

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

/// Money → Remittance (mobile): preview a period's courier payable, save
/// it as a frozen statement, print or delete it. Mirrors the desktop
/// workspace; both compute through [Statements] so figures cannot drift.
class RemittanceView extends ConsumerStatefulWidget {
  const RemittanceView({super.key});

  @override
  ConsumerState<RemittanceView> createState() => _RemittanceViewState();
}

class _RemittanceViewState extends ConsumerState<RemittanceView> {
  _RemitPeriod _period = _RemitPeriod.week;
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
      _period = _RemitPeriod.custom;
    });
  }

  String get _customLabel => _customRange == null
      ? _RemitPeriod.custom.label
      : '${Dates.date(_customRange!.start)} – ${Dates.date(_customRange!.end)}';

  Remittance _build(String id, List<Bill> bills, int? rateBp) {
    final range = _periodRange(_period, _customRange, DateTime.now());
    return Statements.buildRemittance(
      id: id,
      bills: bills,
      from: range.from,
      toInclusive: range.to,
      commissionRateBp: rateBp,
      createdAt: DateTime.now(),
    );
  }

  Future<void> _print(Remittance remittance) async {
    Haptics.tap();
    final setup = ref.read(setupControllerProvider);
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildRemittanceStatement(
          remittance: remittance,
          businessName: setup.businessName,
          branchLine: setup.pdfBranchLine,
        ),
      );
    } catch (_) {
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
        title: const Text('Delete remittance?'),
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
  }

  void _create(List<Bill> bills, int? rateBp) {
    final draft = _build(
      'rem-${DateTime.now().microsecondsSinceEpoch}',
      bills,
      rateBp,
    );
    if (draft.billCount == 0) {
      Haptics.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No priced bills in this period to remit yet.'),
        ),
      );
      return;
    }
    Haptics.success();
    ref.read(remittancesProvider.notifier).add(draft);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Remittance saved · payable ${Money.format(draft.payablePaise)}.',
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
    final setup = ref.watch(setupControllerProvider);
    final statements = ref.watch(remittancesProvider);
    final preview = _build('preview', bills, setup.commissionRateBp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final preset in _RemitPeriod.values) ...[
                ChoiceChip(
                  label: Text(
                    preset == _RemitPeriod.custom ? _customLabel : preset.label,
                  ),
                  selected: _period == preset,
                  onSelected: (_) {
                    Haptics.tap();
                    if (preset == _RemitPeriod.custom) {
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
        const SizedBox(height: Space.md),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Preview · ${Dates.date(preview.periodStart)} – '
                '${Dates.date(preview.periodEnd)}',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: Space.sm),
              _fact('Booked value', Money.format(preview.grossPaise)),
              _fact(
                'Commission retained',
                Money.format(preview.commissionPaise),
                tone: scheme.primary,
              ),
              _fact(
                'Payable to courier',
                Money.format(preview.payablePaise),
                tone: scheme.error,
              ),
              _fact(
                'Bills / bookings',
                '${preview.billCount} / ${preview.bookingCount}',
              ),
              if (preview.excludedPendingCount > 0)
                _fact(
                  'Amount-pending excluded',
                  '${preview.excludedPendingCount}',
                  tone: scheme.error,
                ),
              const SizedBox(height: Space.xs),
              FilledButton.icon(
                onPressed: () => _create(bills, setup.commissionRateBp),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Create statement'),
                style: FilledButton.styleFrom(minimumSize: const Size(0, 50)),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.lg),
        if (statements.isEmpty)
          const EmptyState(
            title: 'No remittance statements yet',
            message:
                'Create the first statement above — its figures freeze '
                'at creation.',
            icon: Icons.price_check_outlined,
          )
        else
          for (final r in statements) ...[
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${Dates.date(r.periodStart)} – ${Dates.date(r.periodEnd)}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Print statement',
                        onPressed: () => _print(r),
                        icon: const Icon(Icons.print_outlined, size: 20),
                      ),
                      IconButton(
                        tooltip: 'Delete statement',
                        onPressed: () => _confirmDelete(r),
                        icon: const Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.xs),
                  _fact(
                    'Payable',
                    Money.format(r.payablePaise),
                    tone: scheme.error,
                  ),
                  _fact('Booked', Money.format(r.grossPaise)),
                  _fact('Commission', Money.format(r.commissionPaise)),
                  _fact(
                    'Bills / bookings',
                    '${r.billCount} / ${r.bookingCount}',
                  ),
                  if (r.excludedPendingCount > 0)
                    _fact(
                      'Amount-pending excluded',
                      '${r.excludedPendingCount}',
                      tone: scheme.error,
                    ),
                ],
              ),
            ),
            const SizedBox(height: Space.sm),
          ],
      ],
    );
  }
}
