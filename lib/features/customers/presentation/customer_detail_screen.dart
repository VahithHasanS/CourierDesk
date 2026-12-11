import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../../bills/presentation/bill_detail_screen.dart';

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
      appBar: AppBar(title: Text(customer.name)),
      body: CustomerDetailView(customer: customer),
    );
  }
}

class CustomerDetailView extends ConsumerWidget {
  const CustomerDetailView({super.key, required this.customer});

  final Customer customer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final bills =
        ref
            .watch(billsProvider)
            .where(
              (bill) =>
                  bill.customerId == customer.id ||
                  bill.fromName.toLowerCase() == customer.name.toLowerCase(),
            )
            .toList()
          ..sort((a, b) => b.bookingDate.compareTo(a.bookingDate));

    final gross = bills.fold<int>(0, (sum, bill) => sum + bill.actualPaise);
    final paid = bills.fold<int>(0, (sum, bill) => sum + bill.paidPaise);
    final due = bills.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    final firstDue = bills.firstWhereOrNull((bill) => bill.duePaise > 0);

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
                              name: customer.name,
                              size: 54,
                            ),
                          ),
                          const SizedBox(width: Space.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  customer.name,
                                  maxLines: 2,
                                  style: theme.textTheme.titleLarge?.copyWith(
                                    color: colors.heroForeground,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${customer.phone} · ${customer.city}',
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
                    const SizedBox(height: Space.lg),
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
                            ])
                              SizedBox(width: tileWidth, child: tile),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Bills',
                      subtitle: bills.isEmpty
                          ? 'No bookings yet'
                          : '${bills.length} booking${bills.length == 1 ? '' : 's'}',
                    ),
                    if (bills.isEmpty)
                      const EmptyState(
                        compact: true,
                        title: 'No bills yet',
                        message: 'Create the first bill for this customer and it will show here.',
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
                      title: 'Notes',
                      subtitle: 'Preferences and reminders',
                    ),
                    AppCard(
                      child: Text(
                        customer.notes.isEmpty
                            ? 'No notes yet. Add preferences like “prefers UPI” or “call before delivery”.'
                            : customer.notes,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: customer.notes.isEmpty
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                    ),
                    const SizedBox(height: Space.md),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _call(context, customer),
                            icon: const Icon(Icons.call_outlined, size: 17),
                            label: const Text('Call'),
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
                                    'WhatsApp reminders arrive in a later phase.',
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.chat_outlined, size: 17),
                            label: const Text('WhatsApp'),
                          ),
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

  void _call(BuildContext context, Customer customer) {
    if (customer.phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No phone number saved for this customer.'),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Calling ${customer.phone} is not wired yet.')),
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
                    '${bill.fromCity} → ${bill.toCity}',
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
                MoneyText(
                  bill.actualPaise,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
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
