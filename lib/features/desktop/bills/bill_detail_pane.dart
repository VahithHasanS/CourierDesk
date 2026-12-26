import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/utils/phone.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/utils/whatsapp.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../core/widgets/desktop/desktop_tracking_stepper.dart';
import '../../../core/widgets/desktop/ledger_page.dart';
import '../../bills/presentation/bill_detail_screen.dart';
import '../../complaints/presentation/complaints_screen.dart'
    show showComplaintSheetForBill;
import 'bill_composer_sheet.dart';

/// Desktop bill detail: a sticky header with the bill identity and its
/// actions, then Overview / Payments / Documents / Activity tabs.
///
/// The sections are the same widgets the mobile detail renders (extracted in
/// D2.5), so a fix or a rule lands in both places.
class BillDetailPane extends ConsumerStatefulWidget {
  const BillDetailPane({super.key, required this.bill});

  final Bill bill;

  @override
  ConsumerState<BillDetailPane> createState() => _BillDetailPaneState();
}

class _BillDetailPaneState extends ConsumerState<BillDetailPane>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 4, vsync: this);

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _print(Bill bill) async {
    try {
      await Printing.layoutPdf(onLayout: (_) => buildBillPdf(ref, bill));
    } on Object {
      if (mounted) _snack('Could not open printing.');
    }
  }

  Future<void> _share(Bill bill) async {
    try {
      await Printing.sharePdf(
        bytes: await buildBillPdf(ref, bill),
        filename: '${bill.billNo}.pdf',
      );
    } on Object {
      if (mounted) _snack('Could not share the bill PDF.');
    }
  }

  Future<void> _delete(Bill bill) =>
      confirmDeleteBill(context, ref, bill, popOnSuccess: false);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bill = widget.bill;
    final documents = ref.watch(bulkDocumentsForBillProvider(bill.id));
    final canMessage = bill.isSmall && hasWhatsAppNumber(bill.toPhone);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Sticky header.
        Container(
          padding: const EdgeInsets.fromLTRB(Space.md, Space.sm, Space.xs, 0),
          decoration: BoxDecoration(
            color: scheme.surface,
            border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  // Every action as data so narrow panes can fold the tail
                  // into an overflow menu instead of overflowing.
                  final actions =
                      <
                        ({
                          String tooltip,
                          IconData icon,
                          VoidCallback onPressed,
                          bool destructive,
                        })
                      >[
                        (
                          tooltip: 'Record payment',
                          icon: Icons.payments_outlined,
                          onPressed: bill.actualKnown
                              ? () => showPaymentSheet(context, ref, bill)
                              : () => showSetAmountSheet(context, ref, bill),
                          destructive: false,
                        ),
                        (
                          tooltip: 'Print',
                          icon: Icons.print_outlined,
                          onPressed: () => _print(bill),
                          destructive: false,
                        ),
                        (
                          tooltip: 'Share PDF',
                          icon: Icons.ios_share_rounded,
                          onPressed: () => _share(bill),
                          destructive: false,
                        ),
                        if (bill.isSmall && bill.toPhone.trim().isNotEmpty)
                          (
                            tooltip: 'Call',
                            icon: Icons.call_outlined,
                            onPressed: () async {
                              final ok = await openPhoneDialer(bill.toPhone);
                              if (!ok && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Could not open the phone dialer.',
                                    ),
                                  ),
                                );
                              }
                            },
                            destructive: false,
                          ),
                        if (canMessage)
                          (
                            tooltip: 'SMS',
                            icon: Icons.sms_outlined,
                            onPressed: () {
                              final businessName = ref
                                  .read(setupControllerProvider)
                                  .businessName;
                              openSmsFor(
                                context,
                                bill.toPhone,
                                smsMessageForBill(
                                  bill,
                                  businessName: businessName,
                                ),
                              );
                            },
                            destructive: false,
                          ),
                        if (canMessage)
                          (
                            tooltip: 'WhatsApp',
                            icon: Icons.chat_outlined,
                            onPressed: () {
                              final businessName = ref
                                  .read(setupControllerProvider)
                                  .businessName;
                              openWhatsAppFor(
                                context,
                                bill.toPhone,
                                whatsappMessageForBill(
                                  bill,
                                  businessName: businessName,
                                ),
                              );
                            },
                            destructive: false,
                          ),
                        (
                          tooltip: 'Raise complaint',
                          icon: Icons.support_agent_outlined,
                          onPressed: () =>
                              showComplaintSheetForBill(context, ref, bill),
                          destructive: false,
                        ),
                        (
                          tooltip: 'Edit',
                          icon: Icons.edit_outlined,
                          onPressed: () =>
                              showBillComposerSheet(context, bill: bill),
                          destructive: false,
                        ),
                        (
                          tooltip: 'Delete',
                          icon: Icons.delete_outline_rounded,
                          onPressed: () => _delete(bill),
                          destructive: true,
                        ),
                      ];
                  final compact = constraints.maxWidth < 560;
                  final visible = compact ? actions.take(2).toList() : actions;
                  final overflow = compact
                      ? actions.skip(2).toList()
                      : <
                          ({
                            String tooltip,
                            IconData icon,
                            VoidCallback onPressed,
                            bool destructive,
                          })
                        >[];
                  return Row(
                    children: [
                      Expanded(
                        child: Text(
                          bill.billNo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      StatusPill.payment(bill.paymentStatus, dense: true),
                      const SizedBox(width: Space.xs),
                      for (final action in visible)
                        _Action(
                          tooltip: action.tooltip,
                          icon: action.icon,
                          destructive: action.destructive,
                          onPressed: action.onPressed,
                        ),
                      if (overflow.isNotEmpty)
                        PopupMenuButton<int>(
                          tooltip: 'More actions',
                          icon: const Icon(Icons.more_vert_rounded, size: 18),
                          constraints: const BoxConstraints.tightFor(
                            width: 32,
                            height: 32,
                          ),
                          padding: EdgeInsets.zero,
                          itemBuilder: (context) => [
                            for (final (index, action) in overflow.indexed)
                              PopupMenuItem<int>(
                                value: index,
                                child: Row(
                                  children: [
                                    Icon(
                                      action.icon,
                                      size: 18,
                                      color: action.destructive
                                          ? scheme.error
                                          : null,
                                    ),
                                    const SizedBox(width: Space.sm),
                                    Text(
                                      action.tooltip,
                                      style: TextStyle(
                                        color: action.destructive
                                            ? scheme.error
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          onSelected: (index) =>
                              overflow.elementAt(index).onPressed(),
                        ),
                      const SizedBox(width: Space.xxs),
                    ],
                  );
                },
              ),
              Padding(
                padding: const EdgeInsets.only(top: 2, right: Space.sm),
                child: Text(
                  [
                    displayUpper(bill.toName),
                    bill.routeSummary,
                    Money.format(bill.actualPaise),
                    Dates.date(bill.bookingDate),
                  ].join(' · '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              TabBar(
                controller: _tabs,
                isScrollable: true,
                tabAlignment: TabAlignment.start,
                indicatorSize: TabBarIndicatorSize.tab,
                labelPadding: const EdgeInsets.symmetric(horizontal: Space.sm),
                labelStyle: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                unselectedLabelStyle: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                tabs: [
                  const Tab(height: 36, text: 'Overview'),
                  Tab(
                    height: 36,
                    text: 'Payments (${bill.paidPaise > 0 ? '•' : '0'})',
                  ),
                  if (bill.isBulk)
                    Tab(height: 36, text: 'Documents (${documents.length})')
                  else
                    const Tab(height: 36, text: 'Documents'),
                  const Tab(height: 36, text: 'Activity'),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              _Scrollable(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (bill.isSmall) ...[
                      DesktopTrackingStepper(status: bill.trackingStatus),
                      const SizedBox(height: Space.md),
                    ],
                    BillStatusBanner(bill: bill),
                    const SizedBox(height: Space.md),
                    BillMoneySection(
                      bill: bill,
                      onSetAmount: bill.actualKnown
                          ? null
                          : () => showSetAmountSheet(context, ref, bill),
                    ),
                    const SizedBox(height: Space.md),
                    if (bill.isBulk)
                      _BulkDocuments(
                        bill: bill,
                        documents: documents,
                        onComplete: (document) => showCompleteDocumentSheet(
                          context,
                          ref,
                          bill,
                          document: document,
                        ),
                        onAdd: () =>
                            showCompleteDocumentSheet(context, ref, bill),
                      )
                    else
                      BillRouteSection(bill: bill),
                    const SizedBox(height: Space.md),
                    BillPaymentsSection(
                      bill: bill,
                      payments: ref.watch(paymentsForBillProvider(bill.id)),
                    ),
                    const SizedBox(height: Space.md),
                    BillMetaSection(bill: bill),
                    const SizedBox(height: Space.md),
                    BillTrackingSection(
                      bill: bill,
                      onEdit: () => showTrackingSheet(context, ref, bill),
                    ),
                    const SizedBox(height: Space.md),
                    BillTrackingTimeline(bill: bill),
                  ],
                ),
              ),
              _Scrollable(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: bill.actualKnown
                          ? () => showPaymentSheet(context, ref, bill)
                          : () => showSetAmountSheet(context, ref, bill),
                      icon: const Icon(Icons.payments_outlined, size: 18),
                      label: Text(
                        bill.actualKnown
                            ? 'Record payment'
                            : 'Set the amount first',
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    BillPaymentsSection(
                      bill: bill,
                      payments: ref.watch(paymentsForBillProvider(bill.id)),
                    ),
                  ],
                ),
              ),
              _Scrollable(
                child: bill.isBulk
                    ? _BulkDocuments(
                        bill: bill,
                        documents: documents,
                        onComplete: (document) => showCompleteDocumentSheet(
                          context,
                          ref,
                          bill,
                          document: document,
                        ),
                        onAdd: () =>
                            showCompleteDocumentSheet(context, ref, bill),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          BillTrackingSection(
                            bill: bill,
                            onEdit: () => showTrackingSheet(context, ref, bill),
                          ),
                          const SizedBox(height: Space.md),
                          BillMetaSection(bill: bill),
                        ],
                      ),
              ),
              _Scrollable(child: BillActivitySection(bill: bill)),
            ],
          ),
        ),
      ],
    );
  }
}

class _Scrollable extends StatelessWidget {
  const _Scrollable({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          // Folio sheet: the shared detail sections read as one printed
          // document page on desktop (mobile detail is unchanged).
          child: LedgerSheet(
            padding: const EdgeInsets.all(Space.lg),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _BulkDocuments extends StatelessWidget {
  const _BulkDocuments({
    required this.bill,
    required this.documents,
    required this.onComplete,
    required this.onAdd,
  });

  final Bill bill;
  final List<BulkDocument> documents;
  final ValueChanged<BulkDocument> onComplete;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${documents.length} of ${bill.quantity} documents completed',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            FilledButton.tonalIcon(
              onPressed: documents.length >= bill.quantity ? null : onAdd,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Complete document'),
            ),
          ],
        ),
        const SizedBox(height: Space.sm),
        if (documents.isEmpty)
          Text(
            'No documents completed yet.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          )
        else
          for (final document in documents)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                document.status.isTerminal
                    ? Icons.check_circle_outline_rounded
                    : Icons.description_outlined,
                size: 18,
              ),
              title: Text(
                document.toName.isEmpty
                    ? 'Document'
                    : displayUpper(document.toName),
              ),
              subtitle: Text(
                [
                  displayUpper(document.toCity),
                  if ((document.trackingId ?? '').isNotEmpty)
                    document.trackingId!,
                  document.status.label,
                ].where((value) => value.isNotEmpty).join(' · '),
              ),
              trailing: IconButton(
                tooltip: 'Edit document',
                icon: const Icon(Icons.edit_outlined, size: 16),
                onPressed: () => onComplete(document),
              ),
            ),
      ],
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({
    required this.tooltip,
    required this.icon,
    required this.onPressed,
    this.destructive = false,
  });

  final String tooltip;
  final IconData icon;
  final VoidCallback onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      iconSize: 18,
      constraints: const BoxConstraints.tightFor(width: 32, height: 32),
      padding: EdgeInsets.zero,
      icon: Icon(icon, color: destructive ? scheme.error : null),
    );
  }
}
