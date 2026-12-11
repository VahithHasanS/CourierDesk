import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

class BillDetailScreen extends ConsumerWidget {
  const BillDetailScreen({super.key, required this.billId});

  final String billId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bill = ref.watch(billByIdProvider(billId));
    if (bill == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bill')),
        body: const EmptyState(
          title: 'Bill not found',
          message: 'It may have been removed. Go back to the bill list.',
          icon: Icons.receipt_long_outlined,
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(bill.billNo),
        actions: [
          IconButton(
            tooltip: 'Share bill PDF',
            onPressed: () => _shareBillPdf(context, ref, bill),
            icon: const Icon(Icons.ios_share_rounded, size: 20),
          ),
          const SizedBox(width: Space.xxs),
        ],
      ),
      body: BillDetailView(bill: bill),
    );
  }

  Future<void> _shareBillPdf(
    BuildContext context,
    WidgetRef ref,
    Bill bill,
  ) async {
    Haptics.tap();
    try {
      final bytes = await BillPdf.buildBill(
        bill: bill,
        businessName: ref.read(setupControllerProvider).businessName,
        payments: ref.read(paymentsForBillProvider(bill.id)),
      );
      await Printing.sharePdf(bytes: bytes, filename: '${bill.billNo}.pdf');
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the bill PDF.')),
      );
    }
  }
}

/// The scrollable body, reused by the tablet master–detail pane.
class BillDetailView extends ConsumerWidget {
  const BillDetailView({super.key, required this.bill});

  final Bill bill;

  Future<void> _printBill(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildBill(
          bill: bill,
          businessName: ref.read(setupControllerProvider).businessName,
          payments: ref.read(paymentsForBillProvider(bill.id)),
        ),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open printing.')));
    }
  }

  Future<void> _shareBill(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    try {
      final bytes = await BillPdf.buildBill(
        bill: bill,
        businessName: ref.read(setupControllerProvider).businessName,
        payments: ref.read(paymentsForBillProvider(bill.id)),
      );
      await Printing.sharePdf(bytes: bytes, filename: '${bill.billNo}.pdf');
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the bill PDF.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, 120),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatusBanner(bill: bill),
                    const SizedBox(height: Space.md),
                    _MoneyCard(bill: bill),
                    const SizedBox(height: Space.md),
                    _RouteCard(bill: bill),
                    const SizedBox(height: Space.lg),
                    SectionHeader(
                      title: 'Actions',
                      subtitle: 'What happens next',
                    ),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () =>
                                showPaymentSheet(context, ref, bill),
                            icon: const Icon(Icons.payments_outlined, size: 18),
                            label: const Text('Record payment'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                showTrackingSheet(context, ref, bill),
                            icon: const Icon(
                              Icons.local_shipping_outlined,
                              size: 18,
                            ),
                            label: const Text('Update tracking'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Haptics.tap();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Copying a bill is enabled in Phase 1.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy_rounded, size: 17),
                            label: const Text('Duplicate'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _printBill(context, ref),
                            icon: const Icon(Icons.print_rounded, size: 18),
                            label: const Text('Print bill'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _shareBill(context, ref),
                            icon: const Icon(Icons.ios_share_rounded, size: 18),
                            label: const Text('Share PDF'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Tracking',
                      subtitle: bill.awb == null
                          ? 'No AWB yet'
                          : 'AWB ${bill.awb}',
                    ),
                    _TrackingTimeline(bill: bill),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Payments',
                      subtitle: bill.paidPaise == 0
                          ? 'Nothing collected yet'
                          : '${Money.format(bill.paidPaise)} collected',
                    ),
                    if (bill.paidPaise == 0)
                      AppCard(
                        child: Row(
                          children: [
                            Icon(
                              Icons.hourglass_empty_rounded,
                              color: colors.warning,
                            ),
                            const SizedBox(width: Space.sm),
                            Expanded(
                              child: Text(
                                'No payments recorded. Collect '
                                '${Money.format(bill.duePaise)} to settle this bill.',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    else
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.md,
                          vertical: Space.sm,
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: colors.successSurface,
                                borderRadius: BorderRadius.circular(Radii.sm),
                              ),
                              child: Icon(
                                Icons.check_rounded,
                                color: colors.success,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: Space.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Payment received',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${bill.paymentMethod} · '
                                    '${Dates.date(bill.submittedAt)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            MoneyText(
                              bill.paidPaise,
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colors.success,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: Space.xl),
                    _MetaCard(bill: bill),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final (
      Color background,
      Color foreground,
      IconData icon,
      String note,
    ) = switch (bill.paymentStatus) {
      PaymentStatus.unpaid => (
        colors.dangerSurface,
        colors.danger,
        Icons.error_outline_rounded,
        'No payment has been collected for this bill.',
      ),
      PaymentStatus.pending => (
        colors.warningSurface,
        colors.warning,
        Icons.schedule_rounded,
        '${Money.format(bill.duePaise)} is still due from ${bill.fromName}.',
      ),
      PaymentStatus.paid => (
        colors.successSurface,
        colors.success,
        Icons.check_circle_rounded,
        bill.excessPaise > 0
            ? 'Excess of ${Money.format(bill.excessPaise)} is on this bill.'
            : 'This bill is fully settled.',
      ),
    };

    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: foreground.withValues(alpha: 0.22)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: foreground, size: 20),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bill.paymentStatus.label,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  note,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.xs),
          StatusPill.shipment(bill.trackingStatus, dense: true),
        ],
      ),
    );
  }
}

class _MoneyCard extends StatelessWidget {
  const _MoneyCard({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final progress = bill.actualPaise == 0
        ? 1.0
        : (bill.paidPaise / bill.actualPaise).clamp(0.0, 1.0);

    return AppCard(
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bill value',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    MoneyText(
                      bill.actualPaise,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.8,
                      ),
                    ),
                  ],
                ),
              ),
              if (bill.excessPaise > 0)
                StatusPill(
                  label: 'Excess ${Money.format(bill.excessPaise)}',
                  tone: PillTone.info,
                  dense: true,
                )
              else if (bill.duePaise > 0)
                StatusPill(
                  label: '${Money.format(bill.duePaise)} due',
                  tone: PillTone.danger,
                  dense: true,
                )
              else
                StatusPill(
                  label: 'Settled',
                  tone: PillTone.success,
                  dense: true,
                  icon: Icons.check_rounded,
                ),
            ],
          ),
          const SizedBox(height: Space.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.pill),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: colors.sunkenSurface,
              valueColor: AlwaysStoppedAnimation(
                progress >= 1 ? colors.success : theme.colorScheme.primary,
              ),
            ),
          ),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.lg,
            runSpacing: Space.xs,
            children: [
              _MoneyFact(label: 'Paid', value: bill.paidPaise),
              _MoneyFact(label: 'Balance', value: -bill.duePaise),
            ],
          ),
        ],
      ),
    );
  }
}

class _MoneyFact extends StatelessWidget {
  const _MoneyFact({required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        MoneyText(
          value.abs(),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _RouteCard extends StatelessWidget {
  const _RouteCard({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;

    return AppCard(
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text('Route', style: theme.textTheme.titleSmall)),
              StatusPill(
                label: bill.account,
                tone: bill.isCredit ? PillTone.warning : PillTone.neutral,
                dense: true,
                icon: bill.isCredit
                    ? Icons.credit_card_rounded
                    : Icons.payments_outlined,
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          _RoutePoint(
            label: 'FROM',
            name: bill.fromName,
            city: bill.fromCity,
            phone: bill.fromPhone,
            color: theme.colorScheme.primary,
            isFirst: true,
          ),
          Padding(
            padding: const EdgeInsets.only(left: 9),
            child: Container(
              width: 2,
              height: 26,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [theme.colorScheme.primary, colors.outlineSoft],
                ),
              ),
            ),
          ),
          _RoutePoint(
            label: 'TO',
            name: bill.toName,
            city: bill.toCity,
            phone: bill.toPhone,
            color: colors.info,
            isFirst: false,
          ),
          const SizedBox(height: Space.md),
          Divider(color: colors.outlineSoft),
          const SizedBox(height: Space.sm),
          Wrap(
            spacing: Space.lg,
            runSpacing: Space.xs,
            children: [
              _RouteFact(
                icon: Icons.event_rounded,
                label: 'Booked',
                value: Dates.date(bill.bookingDate),
              ),
              _RouteFact(
                icon: Icons.hub_outlined,
                label: 'Source',
                value: bill.source,
              ),
              _RouteFact(
                icon: Icons.scale_outlined,
                label: 'Weight',
                value: bill.weightGrams == null
                    ? '—'
                    : '${(bill.weightGrams! / 1000).toStringAsFixed(2)} kg',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RoutePoint extends StatelessWidget {
  const _RoutePoint({
    required this.label,
    required this.name,
    required this.city,
    required this.phone,
    required this.color,
    required this.isFirst,
  });

  final String label;
  final String name;
  final String city;
  final String phone;
  final Color color;
  final bool isFirst;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 1.6),
            ),
            child: Center(
              child: Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ),
          ),
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0.8,
                ),
              ),
              Text(name, style: theme.textTheme.titleSmall),
              Text(
                '$city${phone.isEmpty ? '' : ' · $phone'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        if (phone.isNotEmpty)
          IconButton(
            tooltip: 'Call $name',
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Calling $phone is not wired yet.')),
            ),
            icon: const Icon(Icons.call_outlined, size: 18),
          ),
      ],
    );
  }
}

class _RouteFact extends StatelessWidget {
  const _RouteFact({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
        const SizedBox(width: 5),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(value, style: theme.textTheme.labelMedium),
          ],
        ),
      ],
    );
  }
}

class _TrackingTimeline extends StatelessWidget {
  const _TrackingTimeline({required this.bill});

  final Bill bill;

  static const _flow = [
    ShipmentStatus.booked,
    ShipmentStatus.pickedUp,
    ShipmentStatus.inTransit,
    ShipmentStatus.outForDelivery,
    ShipmentStatus.delivered,
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final currentIndex = _flow.indexOf(bill.trackingStatus);

    return AppCard(
      padding: const EdgeInsets.all(Space.md),
      child: Column(
        children: [
          for (var index = 0; index < _flow.length; index++)
            Builder(
              builder: (context) {
                final done = currentIndex >= 0 ? index <= currentIndex : false;
                final isCurrent = index == currentIndex;
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: done
                                ? (isCurrent
                                      ? theme.colorScheme.primary
                                      : colors.success)
                                : colors.sunkenSurface,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: done
                                  ? (isCurrent
                                        ? theme.colorScheme.primary
                                        : colors.success)
                                  : colors.outlineSoft,
                              width: 1.4,
                            ),
                          ),
                          child: done
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 11,
                                  color: isCurrent
                                      ? theme.colorScheme.onPrimary
                                      : colors.onSuccess,
                                )
                              : null,
                        ),
                        if (index != _flow.length - 1)
                          Container(
                            width: 2,
                            height: 34,
                            color: done
                                ? colors.success.withValues(alpha: 0.5)
                                : colors.outlineSoft,
                          ),
                      ],
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: Space.sm),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _flow[index].label,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: isCurrent
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: done
                                    ? theme.colorScheme.onSurface
                                    : theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            if (index == 0)
                              Text(
                                '${Dates.date(bill.bookingDate)} · ${bill.fromCity}',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              )
                            else if (isCurrent)
                              Text(
                                'Latest update',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    if (isCurrent)
                      StatusPill(
                        label: 'Current',
                        tone: PillTone.brand,
                        dense: true,
                      ),
                  ],
                );
              },
            ),
          if (bill.trackingStatus == ShipmentStatus.rto ||
              bill.trackingStatus == ShipmentStatus.cancelled)
            Padding(
              padding: const EdgeInsets.only(top: Space.xs),
              child: StatusPill.shipment(bill.trackingStatus),
            ),
        ],
      ),
    );
  }
}

class _MetaCard extends StatelessWidget {
  const _MetaCard({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Details', style: theme.textTheme.titleSmall),
          const SizedBox(height: Space.xs),
          _MetaRow(label: 'Bill number', value: bill.billNo),
          _MetaRow(label: 'Submitted', value: Dates.time(bill.submittedAt)),
          _MetaRow(label: 'Payment method', value: bill.paymentMethod),
          _MetaRow(label: 'Booked by', value: bill.source),
          if (bill.remarks.isNotEmpty)
            _MetaRow(label: 'Remarks', value: bill.remarks),
        ],
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Payment sheet: amount prefilled with the exact due, method chips, and a
/// live new-balance preview.
Future<void> showPaymentSheet(
  BuildContext context,
  WidgetRef ref,
  Bill bill,
) async {
  final due = bill.duePaise > 0 ? bill.duePaise : bill.actualPaise;
  final controller = TextEditingController(
    text: (due / 100).toStringAsFixed(due % 100 == 0 ? 0 : 2),
  );
  var method = 'Wallet';
  final messenger = ScaffoldMessenger.of(context);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          final parsed = Money.tryParseToPaise(controller.text) ?? 0;
          final newPaid = bill.paidPaise + parsed;
          final balance = newPaid - bill.actualPaise;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              Space.md,
              Space.xs,
              Space.md,
              MediaQuery.viewInsetsOf(context).bottom + Space.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Record payment', style: theme.textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  '${bill.fromName} · ${bill.billNo}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.md),
                TextField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  autofocus: true,
                  onChanged: (_) => setState(() {}),
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Amount',
                    prefixText: '₹ ',
                  ),
                ),
                const SizedBox(height: Space.md),
                Wrap(
                  spacing: Space.xs,
                  runSpacing: Space.xs,
                  children: [
                    for (final option in const [
                      'Wallet',
                      'UPI',
                      'Bank Transfer',
                      'Cash',
                      'Cheque',
                    ])
                      ChoiceChip(
                        label: Text(option),
                        selected: method == option,
                        onSelected: (_) {
                          Haptics.tap();
                          setState(() => method = option);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: Space.md),
                Container(
                  padding: const EdgeInsets.all(Space.sm + 2),
                  decoration: BoxDecoration(
                    color: context.palette.sunkenSurface,
                    borderRadius: BorderRadius.circular(Radii.md),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          balance < 0
                              ? 'Still due after this payment'
                              : balance == 0
                              ? 'This settles the bill'
                              : 'Excess after this payment',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      MoneyText(
                        balance.abs(),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: balance < 0
                              ? context.palette.danger
                              : context.palette.success,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.md),
                FilledButton(
                  onPressed: parsed <= 0
                      ? null
                      : () {
                          ref
                              .read(billsProvider.notifier)
                              .recordPayment(bill.id, parsed, method);
                          if (bill.customerId.isNotEmpty) {
                            ref
                                .read(customersProvider.notifier)
                                .reduceDue(bill.customerId, parsed);
                          }
                          Haptics.success();
                          Navigator.of(context).pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                '${Money.format(parsed)} recorded for '
                                '${bill.billNo}.',
                              ),
                            ),
                          );
                        },
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: const Text('Save payment'),
                ),
              ],
            ),
          );
        },
      );
    },
  );
  controller.dispose();
}

Future<void> showTrackingSheet(
  BuildContext context,
  WidgetRef ref,
  Bill bill,
) async {
  var selected = bill.trackingStatus;
  final awbController = TextEditingController(text: bill.awb ?? '');
  final messenger = ScaffoldMessenger.of(context);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          return Padding(
            padding: EdgeInsets.fromLTRB(
              Space.md,
              Space.xs,
              Space.md,
              MediaQuery.viewInsetsOf(context).bottom + Space.md,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Update tracking', style: theme.textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  '${bill.billNo} · ${bill.routeSummary}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.md),
                Wrap(
                  spacing: Space.xs,
                  runSpacing: Space.xs,
                  children: [
                    for (final status in ShipmentStatus.values)
                      ChoiceChip(
                        label: Text(status.label),
                        selected: selected == status,
                        onSelected: (_) {
                          Haptics.tap();
                          setState(() => selected = status);
                        },
                      ),
                  ],
                ),
                const SizedBox(height: Space.md),
                TextField(
                  controller: awbController,
                  decoration: const InputDecoration(
                    labelText: 'AWB / tracking number',
                    hintText: 'Optional',
                  ),
                ),
                const SizedBox(height: Space.md),
                FilledButton(
                  onPressed: () {
                    ref
                        .read(billsProvider.notifier)
                        .updateTracking(
                          bill.id,
                          selected,
                          awb: awbController.text.trim().isEmpty
                              ? null
                              : awbController.text.trim(),
                        );
                    Haptics.success();
                    Navigator.of(context).pop();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text('Tracking updated to ${selected.label}.'),
                      ),
                    );
                  },
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: const Text('Save update'),
                ),
              ],
            ),
          );
        },
      );
    },
  );
  awbController.dispose();
}

/// Small helper so list rows can open detail on phone and select on tablet.
void openBill(BuildContext context, WidgetRef ref, String billId, bool wide) {
  if (wide) {
    ref.read(selectedBillIdProvider.notifier).select(billId);
  } else {
    context.push('/bills/$billId');
  }
}

/// Kept for the tablet empty pane.
class BillDetailPlaceholder extends StatelessWidget {
  const BillDetailPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      title: 'Select a bill',
      message:
          'Choose a bill from the list to see its money, route and tracking.',
      icon: Icons.receipt_long_outlined,
    );
  }
}
