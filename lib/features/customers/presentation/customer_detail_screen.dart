import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/documents/invoice_issue.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/phone.dart';
import '../../../core/utils/whatsapp.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../../bills/presentation/bill_detail_screen.dart'
    show openSmsFor, openWhatsAppFor, showPaymentSheet;
import 'customer_edit.dart'
    show CustomerDeleteMode, confirmDeleteCustomer, showEditCustomerSheet;

class CustomerDetailScreen extends ConsumerWidget {
  const CustomerDetailScreen({super.key, required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customer = ref.watch(customerByIdProvider(customerId));
    if (customer == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Customer')),
        body: const EmptyState(
          title: 'Customer not found',
          message: 'This profile may have been archived.',
          icon: Icons.person_off_outlined,
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(displayUpper(customer.name))),
      body: CustomerDetailView(customer: customer),
    );
  }
}

class CustomerDetailView extends ConsumerStatefulWidget {
  const CustomerDetailView({super.key, required this.customer});

  final Customer customer;

  @override
  ConsumerState<CustomerDetailView> createState() => _CustomerDetailViewState();
}

class _CustomerDetailViewState extends ConsumerState<CustomerDetailView> {
  DateTimeRange? _range;

  bool _inRange(DateTime value) {
    final range = _range;
    if (range == null) return true;
    final day = DateTime(value.year, value.month, value.day);
    final start = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    );
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    return !day.isBefore(start) && !day.isAfter(end);
  }

  Future<void> _pickRange() async {
    Haptics.tap();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _range,
      helpText: 'Filter bookings by date',
    );
    if (picked != null && mounted) {
      setState(() => _range = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final customer = widget.customer;
    final allBills =
        ref
            .watch(billsProvider)
            .where(
              (bill) =>
                  bill.customerId == customer.id ||
                  bill.fromName.toLowerCase() == customer.name.toLowerCase(),
            )
            .toList()
          ..sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
    final bills = allBills.where((bill) => _inRange(bill.bookingDate)).toList();

    final gross = bills.fold<int>(
      0,
      (sum, bill) => sum + (bill.actualKnown ? bill.actualPaise : 0),
    );
    final paid = bills.fold<int>(0, (sum, bill) => sum + bill.paidPaise);
    final due = bills.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    final bookings = bills.fold<int>(0, (sum, bill) => sum + bill.bookingCount);
    final firstDue = bills.firstWhereOrNull((bill) => bill.duePaise > 0);

    final documents = ref.watch(bulkDocumentsProvider);
    final bulkIds = bills
        .where((bill) => bill.isBulk)
        .map((bill) => bill.id)
        .toSet();
    const trackedStages = [
      ShipmentStatus.booked,
      ShipmentStatus.pickedUp,
      ShipmentStatus.inTransit,
      ShipmentStatus.outForDelivery,
      ShipmentStatus.delivered,
    ];
    final stageCounts = <ShipmentStatus, int>{
      for (final stage in trackedStages) stage: 0,
    };
    for (final bill in bills.where((bill) => bill.isSmall)) {
      final stage = bill.trackingStatus;
      if (stageCounts.containsKey(stage)) {
        stageCounts[stage] = stageCounts[stage]! + 1;
      }
    }
    for (final document in documents) {
      if (!bulkIds.contains(document.billId)) continue;
      final stage = document.status;
      if (stageCounts.containsKey(stage)) {
        stageCounts[stage] = stageCounts[stage]! + 1;
      }
    }
    // Bulk documents not completed yet are still bookings — they sit at
    // the Booked stage until their destination is filled in.
    for (final bill in bills.where((bill) => bill.isBulk)) {
      final done = documents
          .where((document) => document.billId == bill.id)
          .length;
      final remaining = bill.quantity - done;
      if (remaining > 0) {
        stageCounts[ShipmentStatus.booked] =
            stageCounts[ShipmentStatus.booked]! + remaining;
      }
    }

    final complaints =
        ref
            .watch(complaintsProvider)
            .where(
              (complaint) =>
                  complaint.customerName.toLowerCase() ==
                      customer.name.toLowerCase() &&
                  _inRange(complaint.createdAt),
            )
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(Space.md, Space.md, Space.md, 120),
          sliver: SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(Space.md),
                      decoration: BoxDecoration(
                        gradient: colors.heroGradient,
                        borderRadius: BorderRadius.circular(Radii.xl),
                        boxShadow: [
                          BoxShadow(
                            color: colors.glow,
                            blurRadius: 26,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: CustomerAvatar(
                              name: displayUpper(customer.name),
                              size: 54,
                            ),
                          ),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  displayUpper(customer.name),
                                  maxLines: 2,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: colors.heroForeground,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${customer.phone} · ${displayUpper(customer.city)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: colors.heroMuted,
                                  ),
                                ),
                                const SizedBox(height: Space.xxs),
                                StatusPill(
                                  label:
                                      '${customer.account} account · ${customer.billCount} bills',
                                  tone: PillTone.brand,
                                  dense: true,
                                  icon: Icons.workspace_premium_outlined,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: Space.xs),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                due > 0 ? 'Due' : 'Settled',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.heroMuted,
                                ),
                              ),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                child: MoneyText(
                                  due,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: colors.heroForeground,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              Haptics.tap();
                              context.push('/bills/new');
                            },
                            icon: const Icon(Icons.add_rounded, size: 18),
                            label: const Text('New bill'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                          ),
                        ),
                        const SizedBox(width: Space.xs),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: firstDue == null
                                ? null
                                : () =>
                                      showPaymentSheet(context, ref, firstDue),
                            icon: const Icon(Icons.payments_outlined, size: 18),
                            label: const Text('Collect'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _range == null
                                ? 'All-time figures'
                                : '${Dates.date(_range!.start)} – '
                                      '${Dates.date(_range!.end)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                        if (_range != null)
                          IconButton(
                            tooltip: 'Clear dates',
                            onPressed: () => setState(() => _range = null),
                            icon: const Icon(Icons.close_rounded, size: 18),
                          ),
                        TextButton.icon(
                          onPressed: _pickRange,
                          icon: const Icon(Icons.date_range_rounded, size: 16),
                          label: Text(
                            _range == null ? 'Pick dates' : 'Change dates',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: Space.xs),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const gap = Space.xs;
                        final columns = constraints.maxWidth >= 560 ? 3 : 1;
                        final tileWidth =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;
                        return Wrap(
                          spacing: gap,
                          runSpacing: gap,
                          children: [
                            for (final tile in [
                              _Stat(
                                label: 'Gross bookings',
                                value: Money.format(gross, compact: true),
                              ),
                              _Stat(
                                label: 'Collected',
                                value: Money.format(paid, compact: true),
                              ),
                              _Stat(
                                label: 'Outstanding',
                                value: Money.format(due, compact: true),
                                danger: due > 0,
                              ),
                              _Stat(label: 'Bookings', value: '$bookings'),
                            ])
                              SizedBox(width: tileWidth, child: tile),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Tracking stages',
                      subtitle: bills.isEmpty
                          ? 'No bookings in this period'
                          : 'Where $bookings document'
                                '${bookings == 1 ? '' : 's'} stand',
                    ),
                    AppCard(
                      child: Wrap(
                        spacing: Space.md,
                        runSpacing: Space.sm,
                        children: [
                          for (final stage in trackedStages)
                            _StageStat(
                              label: stage.label,
                              count: stageCounts[stage] ?? 0,
                              icon: switch (stage) {
                                ShipmentStatus.booked =>
                                  Icons.receipt_long_outlined,
                                ShipmentStatus.pickedUp =>
                                  Icons.inventory_2_outlined,
                                ShipmentStatus.inTransit =>
                                  Icons.local_shipping_outlined,
                                ShipmentStatus.outForDelivery =>
                                  Icons.delivery_dining_outlined,
                                _ => Icons.check_circle_outline_rounded,
                              },
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Bills',
                      subtitle: bills.isEmpty
                          ? 'No bookings yet'
                          : '${bills.length} bill${bills.length == 1 ? '' : 's'} · '
                                '$bookings booking${bookings == 1 ? '' : 's'}',
                    ),
                    if (bills.isEmpty)
                      const EmptyState(
                        compact: true,
                        title: 'No bills yet',
                        message:
                            'Create the first bill for this customer and it '
                            'will show here.',
                        icon: Icons.receipt_long_outlined,
                      )
                    else
                      AppCard(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.sm,
                          vertical: Space.xxs,
                        ),
                        child: Column(
                          children: [
                            for (
                              var index = 0;
                              index < bills.length;
                              index++
                            ) ...[
                              _CustomerBillRow(bill: bills[index]),
                              if (index != bills.length - 1)
                                Divider(height: 1, color: colors.outlineSoft),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Complaints',
                      subtitle: complaints.isEmpty
                          ? 'Nothing raised'
                          : '${complaints.length} on record',
                    ),
                    if (complaints.isEmpty)
                      AppCard(
                        child: Text(
                          'No complaints for this customer. Anything raised '
                          'from the Complaints screen will appear here.',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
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
                            for (
                              var index = 0;
                              index < complaints.length;
                              index++
                            ) ...[
                              _ComplaintRow(complaint: complaints[index]),
                              if (index != complaints.length - 1)
                                Divider(height: 1, color: colors.outlineSoft),
                            ],
                          ],
                        ),
                      ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Notes',
                      subtitle: 'Preferences and reminders',
                    ),
                    AppCard(
                      child: Text(
                        customer.notes.isEmpty
                            ? 'No notes yet. Add preferences like “prefers UPI” or “call before delivery”.'
                            : displayUpper(customer.notes),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: customer.notes.isEmpty
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    Wrap(
                      spacing: Space.xs,
                      runSpacing: Space.xs,
                      children: [
                        _ActionButton(
                          label: 'Call',
                          icon: Icons.call_outlined,
                          onPressed: () => _call(context, customer),
                        ),
                        _ActionButton(
                          label: 'WhatsApp',
                          icon: Icons.chat_outlined,
                          onPressed: () =>
                              _message(context, customer, sms: false),
                        ),
                        _ActionButton(
                          label: 'SMS',
                          icon: Icons.sms_outlined,
                          onPressed: () =>
                              _message(context, customer, sms: true),
                        ),
                        _ActionButton(
                          label: 'Invoice',
                          icon: Icons.description_outlined,
                          onPressed: () =>
                              showIssueInvoiceSheet(context, ref, customer),
                        ),
                        _ActionButton(
                          label: 'Edit',
                          icon: Icons.edit_outlined,
                          onPressed: () =>
                              showEditCustomerSheet(context, ref, customer),
                        ),
                        _ActionButton(
                          label: 'Delete',
                          icon: Icons.delete_outline_rounded,
                          destructive: true,
                          onPressed: () => _delete(context, customer),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _call(BuildContext context, Customer customer) async {
    Haptics.tap();
    if (customer.phone.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No phone number saved for this customer.'),
        ),
      );
      return;
    }
    final ok = await openPhoneDialer(customer.phone);
    if (!context.mounted || ok) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not open the phone dialer.')),
    );
  }

  void _message(BuildContext context, Customer customer, {required bool sms}) {
    final number = normalizeWhatsAppNumber(customer.phone);
    if (number == null) {
      Haptics.warning();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No mobile number to message.')),
      );
      return;
    }
    final businessName = ref.read(setupControllerProvider).businessName;
    final text = customerGreetingMessage(
      customer.name,
      businessName: businessName,
      bold: !sms,
    );
    if (sms) {
      openSmsFor(context, customer.phone, text);
    } else {
      openWhatsAppFor(context, customer.phone, text);
    }
  }

  Future<void> _delete(BuildContext context, Customer customer) async {
    final mode = await confirmDeleteCustomer(context, ref, customer);
    if (mode == null || !mounted) return;
    await ref
        .read(customersProvider.notifier)
        .delete(customer.id, deleteBills: mode == CustomerDeleteMode.withBills);
    if (!context.mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.go('/customers');
    }
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.destructive = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, size: 17),
      label: Text(label),
      style: destructive
          ? OutlinedButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
              side: BorderSide(
                color: theme.colorScheme.error.withValues(alpha: 0.5),
              ),
              minimumSize: const Size(0, 44),
            )
          : OutlinedButton.styleFrom(minimumSize: const Size(0, 44)),
    );
  }
}

class _StageStat extends StatelessWidget {
  const _StageStat({
    required this.label,
    required this.count,
    required this.icon,
  });

  final String label;
  final int count;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final active = count > 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: 17,
          color: active ? theme.colorScheme.primary : colors.outlineSoft,
        ),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: active ? null : theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ComplaintRow extends StatelessWidget {
  const _ComplaintRow({required this.complaint});

  final Complaint complaint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.sm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            complaint.status == ComplaintStatus.open
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            size: 18,
            color: complaint.status == ComplaintStatus.open
                ? colors.warning
                : colors.success,
          ),
          const SizedBox(width: Space.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayUpper(complaint.category),
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  displayUpper(complaint.description),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.xs),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              StatusPill(
                label: complaint.status == ComplaintStatus.open
                    ? 'Open'
                    : 'Resolved',
                tone: complaint.status == ComplaintStatus.open
                    ? PillTone.warning
                    : PillTone.success,
                dense: true,
              ),
              const SizedBox(height: 2),
              Text(
                Dates.relative(complaint.createdAt),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value, this.danger = false});

  final String label;
  final String value;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(Space.sm + 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: danger ? context.palette.danger : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerBillRow extends StatelessWidget {
  const _CustomerBillRow({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.md),
      onTap: () {
        Haptics.tap();
        context.push('/bills/${bill.id}');
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.sm,
          vertical: Space.sm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    bill.routeSummary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    '${bill.billNo} · ${Dates.date(bill.bookingDate)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.xs),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (bill.actualKnown)
                  MoneyText(
                    bill.actualPaise,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  )
                else
                  Text(
                    'Pending',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: context.palette.warning,
                    ),
                  ),
                StatusPill.payment(bill.paymentStatus, dense: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
