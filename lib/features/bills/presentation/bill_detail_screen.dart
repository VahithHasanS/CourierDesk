import 'dart:typed_data';

import 'package:barcode_widget/barcode_widget.dart';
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
import '../../../core/utils/display_case.dart';
import '../../../core/utils/phone.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/whatsapp.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../../complaints/presentation/complaints_screen.dart'
    show showComplaintSheetForBill;
import 'bill_composer_screen.dart';

/// Opens WhatsApp (wa.me deep link) to [rawNumber] with [message]
/// pre-filled. No usable number (or no handler) → calm snackbar.
Future<void> openWhatsAppFor(
  BuildContext context,
  String? rawNumber,
  String message,
) async {
  Haptics.tap();
  final number = normalizeWhatsAppNumber(rawNumber);
  if (number == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No mobile number to message on WhatsApp.')),
    );
    return;
  }
  final ok = await openWhatsApp(number, message);
  if (!context.mounted || ok) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(const SnackBar(content: Text('Could not open WhatsApp.')));
}

/// Opens the SMS app (`sms:` deep link) to [rawNumber] with [message]
/// pre-filled. No usable number (or no handler) → calm snackbar.
Future<void> openSmsFor(
  BuildContext context,
  String? rawNumber,
  String message,
) async {
  Haptics.tap();
  final number = normalizeWhatsAppNumber(rawNumber);
  if (number == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('No mobile number to message via SMS.')),
    );
    return;
  }
  final ok = await openSms(number, message);
  if (!context.mounted || ok) return;
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(const SnackBar(content: Text('Could not open the SMS app.')));
}

/// Confirm-then-delete shared by small and bulk detail. Deleting removes
/// the bill (and its payments/documents) on every synced device; the
/// activity history is kept as the audit trail.
Future<void> confirmDeleteBill(
  BuildContext context,
  WidgetRef ref,
  Bill bill, {
  int completedDocuments = 0,
  bool popOnSuccess = true,
}) async {
  Haptics.tap();
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Delete ${bill.billNo}?'),
      content: Text(
        bill.isBulk
            ? 'This bulk bill (${bill.quantity} documents'
                  '${completedDocuments > 0 ? ', $completedDocuments completed' : ''}) '
                  'will be removed from this device and every synced '
                  'device, along with its payments.'
            : 'This bill will be removed from this device and every '
                  'synced device, along with its payments.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(ctx).colorScheme.error,
          ),
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Delete bill'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;
  ref.read(billsProvider.notifier).deleteBill(bill.id);
  Haptics.success();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text('${bill.billNo} deleted.')));
  // The desktop shell calls this from a shortcut, where there is no detail
  // route to pop.
  if (popOnSuccess) context.pop();
}

void openBillEditor(BuildContext context, Bill bill, {int minQuantity = 1}) {
  Haptics.tap();
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => BillComposerScreen(
        kind: bill.kind,
        bill: bill,
        minQuantity: minQuantity,
      ),
    ),
  );
}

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
      body: bill.isBulk
          ? BulkBillDetailView(bill: bill)
          : BillDetailView(bill: bill),
    );
  }

  Future<void> _shareBillPdf(
    BuildContext context,
    WidgetRef ref,
    Bill bill,
  ) async {
    Haptics.tap();
    try {
      await Printing.sharePdf(
        bytes: await buildBillPdf(ref, bill),
        filename: '${bill.billNo}.pdf',
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the bill PDF.')),
      );
    }
  }
}

/// Builds the right printed document: an A5 bill for small parcels, an A5
/// bulk receipt for bulk entries.
Future<Uint8List> buildBillPdf(WidgetRef ref, Bill bill) {
  final setup = ref.read(setupControllerProvider);
  return bill.isBulk
      ? BillPdf.buildBulkReceipt(
          bill: bill,
          businessName: setup.businessName,
          branchLine: setup.pdfBranchLine,
          documents: ref.read(bulkDocumentsForBillProvider(bill.id)),
          payments: ref.read(paymentsForBillProvider(bill.id)),
        )
      : BillPdf.buildBill(
          bill: bill,
          businessName: setup.businessName,
          branchLine: setup.pdfBranchLine,
          payments: ref.read(paymentsForBillProvider(bill.id)),
        );
}

/// The scrollable body, reused by the tablet master–detail pane.
class BillDetailView extends ConsumerWidget {
  const BillDetailView({super.key, required this.bill});

  final Bill bill;

  Future<void> _printBill(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    try {
      await Printing.layoutPdf(onLayout: (_) => buildBillPdf(ref, bill));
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
      await Printing.sharePdf(
        bytes: await buildBillPdf(ref, bill),
        filename: '${bill.billNo}.pdf',
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the bill PDF.')),
      );
    }
  }

  /// Tracking status block: the section title and the shipment timeline.
  /// Ordered after the tracking-id card (see the small-bill layout).
  Widget _trackingBlock(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Tracking',
          subtitle: 'Shipment progress · ${bill.trackingStatus.label}',
        ),
        BillTrackingTimeline(bill: bill),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final payments = ref.watch(paymentsForBillProvider(bill.id));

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
                    _CustomerHeading(bill: bill),
                    const SizedBox(height: Space.sm),
                    BillStatusBanner(bill: bill),
                    const SizedBox(height: Space.md),
                    BillMoneySection(
                      bill: bill,
                      onSetAmount: () => showSetAmountSheet(context, ref, bill),
                    ),
                    const SizedBox(height: Space.md),
                    BillRouteSection(bill: bill),
                    const SizedBox(height: Space.md),
                    BillPaymentsSection(bill: bill, payments: payments),
                    const SizedBox(height: Space.md),
                    BillMetaSection(bill: bill),
                    const SizedBox(height: Space.md),
                    BillTrackingSection(
                      bill: bill,
                      onEdit: () => showTrackingSheet(context, ref, bill),
                    ),
                    const SizedBox(height: Space.xl),
                    _trackingBlock(context),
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
                    const SizedBox(height: Space.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: hasWhatsAppNumber(bill.toPhone)
                                ? () => openWhatsAppFor(
                                    context,
                                    bill.toPhone,
                                    whatsappMessageForBill(
                                      bill,
                                      businessName: ref
                                          .read(setupControllerProvider)
                                          .businessName,
                                    ),
                                  )
                                : null,
                            icon: const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('WhatsApp'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: hasWhatsAppNumber(bill.toPhone)
                                ? () => openSmsFor(
                                    context,
                                    bill.toPhone,
                                    smsMessageForBill(
                                      bill,
                                      businessName: ref
                                          .read(setupControllerProvider)
                                          .businessName,
                                    ),
                                  )
                                : null,
                            icon: const Icon(Icons.sms_outlined, size: 18),
                            label: const Text('SMS'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (!hasWhatsAppNumber(bill.toPhone)) ...[
                      const SizedBox(height: Space.xxs),
                      Text(
                        'Add the consignee mobile number to message '
                        'them on WhatsApp or SMS.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: Space.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => openBillEditor(context, bill),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit bill'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                confirmDeleteBill(context, ref, bill),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Delete bill'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                              foregroundColor: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            showComplaintSheetForBill(context, ref, bill),
                        icon: const Icon(
                          Icons.support_agent_outlined,
                          size: 18,
                        ),
                        label: const Text('Raise complaint'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    BillActivitySection(bill: bill),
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

/// Who this bill belongs to, shown at the very top of the mobile detail so the
/// summary screen is never anonymous after opening it from a customer row.
class _CustomerHeading extends StatelessWidget {
  const _CustomerHeading({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = displayUpper(bill.fromName.trim());
    final initials = name.isEmpty
        ? '?'
        : name
              .split(RegExp(r'\s+'))
              .take(2)
              .map((part) => part.substring(0, 1).toUpperCase())
              .join();
    return Row(
      children: [
        CircleAvatar(
          radius: 20,
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            initials,
            style: theme.textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: theme.colorScheme.onPrimaryContainer,
            ),
          ),
        ),
        const SizedBox(width: Space.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name.isEmpty ? 'Customer' : name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              Text(
                'Customer · ${bill.billNo}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class BillStatusBanner extends StatelessWidget {
  const BillStatusBanner({super.key, required this.bill});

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
      PaymentStatus.amountPending => (
        colors.warningSurface,
        colors.warning,
        Icons.edit_note_rounded,
        'The actual amount has not been agreed yet. Set it when the '
            'customer confirms.',
      ),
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
        '${Money.format(bill.duePaise)} is still due from ${displayUpper(bill.fromName)}.',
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

class BillMoneySection extends StatelessWidget {
  const BillMoneySection({super.key, required this.bill, this.onSetAmount});

  final Bill bill;
  final VoidCallback? onSetAmount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final progress = !bill.actualKnown
        ? 0.0
        : bill.actualPaise == 0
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
                    if (bill.actualKnown)
                      MoneyText(
                        bill.actualPaise,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      )
                    else
                      Text(
                        'Amount pending',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colors.warning,
                        ),
                      ),
                  ],
                ),
              ),
              if (!bill.actualKnown)
                StatusPill(
                  label: 'Set amount',
                  tone: PillTone.warning,
                  dense: true,
                  icon: Icons.edit_note_rounded,
                )
              else if (bill.excessPaise > 0)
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
          if (!bill.actualKnown && onSetAmount != null) ...[
            const SizedBox(height: Space.sm),
            OutlinedButton.icon(
              onPressed: onSetAmount,
              icon: const Icon(Icons.edit_note_rounded, size: 18),
              label: const Text('Set actual amount'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(0, 46)),
            ),
          ],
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

class BillRouteSection extends StatelessWidget {
  const BillRouteSection({super.key, required this.bill});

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
            name: displayUpper(bill.fromName),
            city: displayUpper(bill.fromCity),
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
            name: displayUpper(bill.toName),
            city: displayUpper(bill.toCity),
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
                value: displayUpper(bill.source),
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
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            onPressed: () async {
              Haptics.tap();
              final ok = await openPhoneDialer(phone);
              if (!context.mounted || ok) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Could not open the phone dialer.'),
                ),
              );
            },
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

class BillTrackingSection extends StatelessWidget {
  const BillTrackingSection({
    super.key,
    required this.bill,
    required this.onEdit,
  });

  final Bill bill;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final trackingId = bill.trackingId;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Tracking ID', style: theme.textTheme.titleSmall),
              ),
              TextButton.icon(
                onPressed: onEdit,
                icon: Icon(
                  trackingId == null ? Icons.add_rounded : Icons.edit_outlined,
                  size: 16,
                ),
                label: Text(trackingId == null ? 'Add' : 'Change'),
              ),
            ],
          ),
          if (trackingId == null || trackingId.isEmpty)
            Text(
              'Add the branch tracking number and CourierDesk will draw a '
              'scannable Code 128 barcode on screen and on the printed bill.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else ...[
            Center(
              child: Container(
                padding: const EdgeInsets.all(Space.sm),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(Radii.md),
                  border: Border.all(color: colors.outlineSoft),
                ),
                child: BarcodeWidget(
                  barcode: Barcode.code128(),
                  data: trackingId,
                  height: 62,
                  drawText: false,
                  color: Colors.black,
                  backgroundColor: Colors.white,
                  errorBuilder: (context, error) => Text(
                    'This value cannot be drawn as a Code 128 barcode.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.danger,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: Space.xs),
            Center(
              child: SelectableText(
                trackingId,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class BillPaymentsSection extends StatelessWidget {
  const BillPaymentsSection({
    super.key,
    required this.bill,
    required this.payments,
  });

  final Bill bill;
  final List<BillPayment> payments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Payments',
          subtitle: payments.isEmpty
              ? 'Nothing collected yet'
              : '${Money.format(bill.paidPaise)} collected · '
                    '${payments.length} payment${payments.length == 1 ? '' : 's'}',
        ),
        if (payments.isEmpty)
          AppCard(
            child: Row(
              children: [
                Icon(Icons.hourglass_empty_rounded, color: colors.warning),
                const SizedBox(width: Space.sm),
                Expanded(
                  child: Text(
                    bill.actualKnown
                        ? 'No payments recorded. Collect '
                              '${Money.format(bill.duePaise)} to settle this bill.'
                        : 'No payments recorded yet. Advances can be collected '
                              'before the amount is agreed.',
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
              horizontal: Space.sm,
              vertical: Space.xxs,
            ),
            child: Column(
              children: [
                for (var index = 0; index < payments.length; index++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.xs,
                      vertical: Space.sm,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: colors.successSurface,
                            borderRadius: BorderRadius.circular(Radii.sm),
                          ),
                          child: Icon(
                            Icons.check_rounded,
                            color: colors.success,
                            size: 17,
                          ),
                        ),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                payments[index].method,
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                Dates.dateTime(payments[index].paidAt),
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        MoneyText(
                          payments[index].amountPaise,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.success,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (index != payments.length - 1)
                    Divider(height: 1, color: colors.outlineSoft),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

/// Bulk bill detail: money, document progress, completed documents and the
/// shared payment ledger. Documents are completed one at a time as they arrive.
class BulkBillDetailView extends ConsumerWidget {
  const BulkBillDetailView({super.key, required this.bill});

  final Bill bill;

  Future<void> _print(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    try {
      await Printing.layoutPdf(onLayout: (_) => buildBillPdf(ref, bill));
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open printing.')));
    }
  }

  Future<void> _share(BuildContext context, WidgetRef ref) async {
    Haptics.tap();
    try {
      await Printing.sharePdf(
        bytes: await buildBillPdf(ref, bill),
        filename: '${bill.billNo}.pdf',
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not share the bulk receipt.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final documents = ref.watch(bulkDocumentsForBillProvider(bill.id));
    final payments = ref.watch(paymentsForBillProvider(bill.id));
    final done = documents.length;
    final canComplete = done < bill.quantity;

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
                    _CustomerHeading(bill: bill),
                    const SizedBox(height: Space.sm),
                    _BulkStatusBanner(bill: bill, completed: done),
                    const SizedBox(height: Space.md),
                    BillMoneySection(
                      bill: bill,
                      onSetAmount: () => showSetAmountSheet(context, ref, bill),
                    ),
                    const SizedBox(height: Space.md),
                    AppCard(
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
                                      'Documents',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                    Text(
                                      '$done of ${bill.quantity} completed '
                                      '· ${bill.quantity - done} open',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '${((done / (bill.quantity == 0 ? 1 : bill.quantity)) * 100).round()}%',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: done >= bill.quantity
                                      ? colors.success
                                      : theme.colorScheme.primary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: Space.xs),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(Radii.pill),
                            child: LinearProgressIndicator(
                              value: bill.quantity == 0
                                  ? 0
                                  : (done / bill.quantity).clamp(0.0, 1.0),
                              minHeight: 8,
                              backgroundColor: colors.sunkenSurface,
                              valueColor: AlwaysStoppedAnimation(
                                done >= bill.quantity
                                    ? colors.success
                                    : theme.colorScheme.primary,
                              ),
                            ),
                          ),
                          if (documents.isNotEmpty) ...[
                            const SizedBox(height: Space.sm),
                            for (
                              var index = 0;
                              index < documents.length;
                              index++
                            )
                              _BulkDocumentRow(
                                bill: bill,
                                businessName: ref
                                    .read(setupControllerProvider)
                                    .businessName,
                                document: documents[index],
                                onTap: () => showCompleteDocumentSheet(
                                  context,
                                  ref,
                                  bill,
                                  document: documents[index],
                                ),
                              ),
                          ],
                          const SizedBox(height: Space.sm),
                          FilledButton.icon(
                            onPressed: canComplete
                                ? () => showCompleteDocumentSheet(
                                    context,
                                    ref,
                                    bill,
                                  )
                                : null,
                            icon: Icon(
                              canComplete
                                  ? Icons.playlist_add_rounded
                                  : Icons.check_circle_outline_rounded,
                              size: 18,
                            ),
                            label: Text(
                              canComplete
                                  ? 'Complete a document'
                                  : 'All documents completed',
                            ),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.lg),
                    BillPaymentsSection(bill: bill, payments: payments),
                    const SizedBox(height: Space.xl),
                    BillMetaSection(bill: bill),
                    const SizedBox(height: Space.lg),
                    SectionHeader(
                      title: 'Actions',
                      subtitle: 'Money and paperwork',
                    ),
                    FilledButton.icon(
                      onPressed: () => showPaymentSheet(context, ref, bill),
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: const Text('Record payment'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(0, 50),
                      ),
                    ),
                    const SizedBox(height: Space.xs),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _print(context, ref),
                            icon: const Icon(Icons.print_rounded, size: 18),
                            label: const Text('Print receipt'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _share(context, ref),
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
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => openBillEditor(
                              context,
                              bill,
                              minQuantity: done,
                            ),
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            label: const Text('Edit bill'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => confirmDeleteBill(
                              context,
                              ref,
                              bill,
                              completedDocuments: done,
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Delete bill'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 50),
                              foregroundColor: theme.colorScheme.error,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () =>
                            showComplaintSheetForBill(context, ref, bill),
                        icon: const Icon(
                          Icons.support_agent_outlined,
                          size: 18,
                        ),
                        label: const Text('Raise complaint'),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 50),
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    BillActivitySection(bill: bill),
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

class _BulkStatusBanner extends StatelessWidget {
  const _BulkStatusBanner({required this.bill, required this.completed});

  final Bill bill;
  final int completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final pending = !bill.actualKnown;
    final background = pending
        ? colors.warningSurface
        : bill.paymentStatus == PaymentStatus.paid
        ? colors.successSurface
        : bill.paymentStatus == PaymentStatus.pending
        ? colors.warningSurface
        : colors.dangerSurface;
    final foreground = pending
        ? colors.warning
        : bill.paymentStatus == PaymentStatus.paid
        ? colors.success
        : bill.paymentStatus == PaymentStatus.pending
        ? colors.warning
        : colors.danger;
    final note = pending
        ? 'The actual amount has not been agreed yet. Advances are welcome; '
              'dues start once the amount is set.'
        : bill.duePaise > 0
        ? '${Money.format(bill.duePaise)} is still due from ${displayUpper(bill.fromName)}.'
        : bill.excessPaise > 0
        ? 'Excess of ${Money.format(bill.excessPaise)} is on this bulk bill.'
        : 'This bulk bill is fully settled.';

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
          Icon(
            pending
                ? Icons.edit_note_rounded
                : bill.paymentStatus == PaymentStatus.paid
                ? Icons.check_circle_rounded
                : Icons.schedule_rounded,
            color: foreground,
            size: 20,
          ),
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
          StatusPill(
            label: '$completed/${bill.quantity}',
            tone: completed >= bill.quantity
                ? PillTone.success
                : PillTone.brand,
            dense: true,
            icon: Icons.inventory_2_outlined,
          ),
        ],
      ),
    );
  }
}

class _BulkDocumentRow extends StatelessWidget {
  const _BulkDocumentRow({
    required this.bill,
    required this.businessName,
    required this.document,
    required this.onTap,
  });

  final Bill bill;
  final String businessName;
  final BulkDocument document;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.md),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Space.xs),
        child: Row(
          children: [
            const SizedBox(width: Space.xxs),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayUpper(document.toName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    '${displayUpper(document.toCity)}'
                    '${document.trackingId == null ? '' : ' · ${document.trackingId}'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.xs),
            StatusPill.shipment(document.status, dense: true),
            if (hasWhatsAppNumber(document.toPhone)) ...[
              IconButton(
                tooltip: 'Message on WhatsApp',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: const Icon(Icons.chat_bubble_outline_rounded, size: 19),
                onPressed: () => openWhatsAppFor(
                  context,
                  document.toPhone,
                  whatsappMessageForDocument(
                    bill,
                    document,
                    businessName: businessName,
                  ),
                ),
              ),
              IconButton(
                tooltip: 'Send SMS',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                icon: const Icon(Icons.sms_outlined, size: 19),
                onPressed: () => openSmsFor(
                  context,
                  document.toPhone,
                  smsMessageForDocument(
                    bill,
                    document,
                    businessName: businessName,
                  ),
                ),
              ),
            ],
            const Icon(Icons.chevron_right_rounded, size: 18),
          ],
        ),
      ),
    );
  }
}

class BillTrackingTimeline extends StatelessWidget {
  const BillTrackingTimeline({super.key, required this.bill});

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
                                '${Dates.date(bill.bookingDate)} · ${displayUpper(bill.fromCity)}',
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

class BillMetaSection extends StatelessWidget {
  const BillMetaSection({super.key, required this.bill});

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
          _MetaRow(
            label: 'Booking date',
            value: Dates.dateTime(bill.bookingDate),
          ),
          _MetaRow(label: 'Submitted', value: Dates.time(bill.submittedAt)),
          if (bill.isBulk) ...[
            _MetaRow(label: 'Type', value: 'Bulk · ${bill.quantity} documents'),
            _MetaRow(label: 'Account', value: bill.account),
          ],
          _MetaRow(label: 'Payment method', value: bill.paymentMethod),
          _MetaRow(label: 'Booked by', value: displayUpper(bill.source)),
          if (bill.remarks.isNotEmpty)
            _MetaRow(label: 'Remarks', value: displayUpper(bill.remarks)),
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
  final amountPending = !bill.actualKnown;
  final due = amountPending
      ? 0
      : bill.duePaise > 0
      ? bill.duePaise
      : bill.actualPaise;
  final controller = TextEditingController(
    text: due <= 0 ? '' : (due / 100).toStringAsFixed(due % 100 == 0 ? 0 : 2),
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
          final balance = amountPending ? 0 : newPaid - bill.actualPaise;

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
                  '${displayUpper(bill.fromName)} · ${bill.billNo}',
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
                          amountPending
                              ? 'Advance recorded — amount still pending'
                              : balance < 0
                              ? 'Still due after this payment'
                              : balance == 0
                              ? 'This settles the bill'
                              : 'Excess after this payment',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      if (!amountPending)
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
                FilledButton(
                  onPressed: () {
                    ref
                        .read(billsProvider.notifier)
                        .updateTracking(bill.id, selected);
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
}

Future<void> showSetAmountSheet(
  BuildContext context,
  WidgetRef ref,
  Bill bill,
) async {
  final controller = TextEditingController(
    text: bill.actualPaise <= 0
        ? ''
        : (bill.actualPaise / 100).toStringAsFixed(
            bill.actualPaise % 100 == 0 ? 0 : 2,
          ),
  );
  final messenger = ScaffoldMessenger.of(context);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          final colors = context.palette;
          final parsed = Money.tryParseToPaise(controller.text) ?? 0;
          final balance = parsed <= 0 ? 0 : bill.paidPaise - parsed;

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
                Text('Set actual amount', style: theme.textTheme.titleLarge),
                const SizedBox(height: 2),
                Text(
                  '${displayUpper(bill.fromName)} · ${bill.billNo}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.xs),
                Text(
                  'This bill was saved before the amount was agreed. Enter it '
                  'now so dues and commission start counting.',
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
                    labelText: 'Actual amount',
                    prefixText: '₹ ',
                  ),
                ),
                const SizedBox(height: Space.md),
                if (parsed > 0)
                  Container(
                    padding: const EdgeInsets.all(Space.sm + 2),
                    decoration: BoxDecoration(
                      color: colors.sunkenSurface,
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            balance < 0
                                ? 'Collect ${Money.format(-balance)} more to '
                                      'settle'
                                : balance == 0
                                ? 'Already settled by the amount collected'
                                : 'Collected so far exceeds this amount',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        MoneyText(
                          parsed,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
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
                              .setAmount(bill.id, parsed);
                          Haptics.success();
                          Navigator.of(context).pop();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                'Amount set to ${Money.format(parsed)} for '
                                '${bill.billNo}.',
                              ),
                            ),
                          );
                        },
                  style: FilledButton.styleFrom(minimumSize: const Size(0, 52)),
                  child: const Text('Save amount'),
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

Future<void> showCompleteDocumentSheet(
  BuildContext context,
  WidgetRef ref,
  Bill bill, {
  BulkDocument? document,
}) async {
  final editing = document != null;
  final nameController = TextEditingController(
    text: displayUpper(document?.toName ?? ''),
  );
  final cityController = TextEditingController(
    text: displayUpper(document?.toCity ?? ''),
  );
  final phoneController = TextEditingController(text: document?.toPhone ?? '');
  final pincodeController = TextEditingController(
    text: document?.toPincode ?? '',
  );
  final addressController = TextEditingController(
    text: document?.toAddress ?? '',
  );
  final trackingController = TextEditingController(
    text: document?.trackingId ?? '',
  );
  var status = document?.status ?? ShipmentStatus.booked;
  final messenger = ScaffoldMessenger.of(context);

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          final theme = Theme.of(context);
          final remaining =
              bill.quantity -
              ref.read(bulkDocumentsForBillProvider(bill.id)).length;
          final canAdd = editing || remaining > 0;

          return Padding(
            padding: EdgeInsets.fromLTRB(
              Space.md,
              Space.xs,
              Space.md,
              MediaQuery.viewInsetsOf(context).bottom + Space.md,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    editing ? 'Edit document' : 'Complete a document',
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    editing
                        ? '${displayUpper(document.toName)} · ${bill.billNo}'
                        : '${bill.billNo} · $remaining of ${bill.quantity} '
                              'open',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  TextField(
                    controller: nameController,
                    inputFormatters: kUppercaseInputFormatters,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Consignee name',
                      hintText: 'Who is this parcel for?',
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: TextField(
                          controller: cityController,
                          inputFormatters: kUppercaseInputFormatters,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            labelText: 'Destination city',
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        flex: 2,
                        child: TextField(
                          controller: pincodeController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Pincode',
                            hintText: 'Optional',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.sm),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Phone',
                      hintText: 'Optional',
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  TextField(
                    controller: addressController,
                    inputFormatters: kUppercaseInputFormatters,
                    textCapitalization: TextCapitalization.characters,
                    minLines: 1,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Address',
                      hintText: 'Optional',
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  TextField(
                    controller: trackingController,
                    inputFormatters: kUppercaseInputFormatters,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Tracking ID',
                      hintText: 'Barcode number for this document',
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  Text('Status', style: theme.textTheme.labelLarge),
                  const SizedBox(height: Space.xs),
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: Space.xs,
                    children: [
                      for (final option in ShipmentStatus.values)
                        ChoiceChip(
                          label: Text(option.label),
                          selected: status == option,
                          onSelected: (_) {
                            Haptics.tap();
                            setState(() => status = option);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  FilledButton(
                    onPressed: !canAdd
                        ? null
                        : () {
                            final name = nameController.text.trim();
                            final city = cityController.text.trim();
                            if (name.isEmpty || city.isEmpty) {
                              messenger.showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Consignee name and destination city are '
                                    'required.',
                                  ),
                                ),
                              );
                              return;
                            }
                            final now = DateTime.now();
                            final tracking = trackingController.text.trim();
                            final saved = editing
                                ? document.copyWith(
                                    toName: name,
                                    toCity: city,
                                    toPhone: phoneController.text.trim(),
                                    toPincode: pincodeController.text.trim(),
                                    toAddress: addressController.text.trim(),
                                    trackingId: tracking.isEmpty
                                        ? document.trackingId
                                        : tracking,
                                    status: status,
                                    updatedAt: now,
                                  )
                                : BulkDocument(
                                    id: 'd-${now.microsecondsSinceEpoch}',
                                    billId: bill.id,
                                    toName: name,
                                    toCity: city,
                                    toPhone: phoneController.text.trim(),
                                    toPincode: pincodeController.text.trim(),
                                    toAddress: addressController.text.trim(),
                                    trackingId: tracking.isEmpty
                                        ? null
                                        : tracking,
                                    status: status,
                                    createdAt: now,
                                    updatedAt: now,
                                  );
                            final controller = ref.read(
                              bulkDocumentsProvider.notifier,
                            );
                            if (editing) {
                              controller.update(saved);
                            } else {
                              controller.add(saved);
                            }
                            Haptics.success();
                            Navigator.of(context).pop();
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  editing
                                      ? 'Document updated.'
                                      : 'Document added — $name to $city.',
                                ),
                              ),
                            );
                          },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    child: Text(
                      !canAdd
                          ? 'All documents already completed'
                          : editing
                          ? 'Save document'
                          : 'Add document',
                    ),
                  ),
                  if (editing) ...[
                    const SizedBox(height: Space.xs),
                    OutlinedButton.icon(
                      onPressed: () {
                        ref
                            .read(bulkDocumentsProvider.notifier)
                            .remove(document.id);
                        Haptics.warning();
                        Navigator.of(context).pop();
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              '${displayUpper(document.toName)} removed.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Remove document'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 48),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      );
    },
  );
  nameController.dispose();
  cityController.dispose();
  phoneController.dispose();
  pincodeController.dispose();
  addressController.dispose();
  trackingController.dispose();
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

/// Bill activity timeline: created, edited, payments, tracking changes
/// and bulk-document events, newest first. Falls back to a synthetic
/// "Bill created" row for bills that predate activity recording.
class BillActivitySection extends ConsumerWidget {
  const BillActivitySection({super.key, required this.bill});

  final Bill bill;

  (IconData, Color) _iconFor(BuildContext context, String kind) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return switch (kind) {
      'created' => (
        Icons.add_circle_outline_rounded,
        theme.colorScheme.primary,
      ),
      'edited' => (Icons.edit_outlined, colors.info),
      'amount_set' => (Icons.sell_outlined, colors.info),
      'payment_recorded' => (Icons.payments_outlined, colors.success),
      'tracking_updated' => (Icons.local_shipping_outlined, colors.info),
      'tracking_id_changed' => (Icons.qr_code_2_rounded, colors.info),
      'quantity_changed' => (Icons.layers_outlined, colors.info),
      'document_completed' => (Icons.checklist_rounded, colors.success),
      'document_updated' => (Icons.edit_note_rounded, colors.info),
      'document_deleted' => (Icons.delete_outline_rounded, colors.warning),
      'deleted' => (Icons.delete_forever_outlined, colors.danger),
      _ => (Icons.history_rounded, theme.colorScheme.onSurfaceVariant),
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final events = ref.watch(billActivityProvider(bill.id)).asData?.value;
    final items = <(String, String, DateTime)>[
      if (events != null)
        for (final e in events) (e.kind, e.summary, e.createdAt),
    ];
    if (items.isEmpty) {
      items.add(('created', 'Bill created', bill.submittedAt));
    }
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(
            title: 'Activity',
            subtitle: 'Everything that happened to this bill',
          ),
          for (var i = 0; i < items.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: _iconFor(
                        context,
                        items[i].$1,
                      ).$2.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _iconFor(context, items[i].$1).$1,
                      size: 16,
                      color: _iconFor(context, items[i].$1).$2,
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: Text(
                      items[i].$2,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  Text(
                    Dates.relative(items[i].$3),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 2),
                  Text(
                    items[i].$3.year.toString(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (i != items.length - 1)
              Divider(height: 1, color: colors.outlineSoft),
          ],
        ],
      ),
    );
  }
}
