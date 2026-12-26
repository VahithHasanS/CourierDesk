import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:printing/printing.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/documents/bill_pdf.dart';
import '../../../core/demo/models.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../../bills/presentation/bill_detail_screen.dart';
import 'remittance_view.dart';

enum MoneyView { dues, payments, expenses, remittance }

class MoneyScreen extends ConsumerStatefulWidget {
  const MoneyScreen({super.key});

  @override
  ConsumerState<MoneyScreen> createState() => _MoneyScreenState();
}

class _MoneyScreenState extends ConsumerState<MoneyScreen> {
  var _view = MoneyView.dues;

  Future<void> _printDuesStatement(
    List<Bill> dueBills,
    int dueTotal,
    String businessName,
  ) async {
    Haptics.tap();
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildStatement(
          title: 'Customer Dues Statement',
          periodLabel: Dates.date(DateTime.now()),
          businessName: businessName,
          branchLine: ref.read(setupControllerProvider).pdfBranchLine,
          headers: const ['Date', 'Bill No', 'Customer', 'Balance due'],
          rows: [
            for (final bill in dueBills)
              [
                Dates.date(bill.bookingDate),
                bill.billNo,
                bill.fromName,
                BillPdf.rupees(bill.duePaise),
              ],
          ],
          totalLabel: 'Total due',
          totalText: BillPdf.rupees(dueTotal),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open printing.')));
    }
  }

  Future<void> _printSettlementStatement(BusinessSetup setup) async {
    Haptics.tap();
    final all = ref.read(billsProvider);
    final start = Insights.startOfWeek(DateTime.now());
    final weekBills =
        all
            .where(
              (b) =>
                  b.actualKnown &&
                  !b.bookingDate.isBefore(start) &&
                  b.bookingDate.isBefore(start.add(const Duration(days: 7))),
            )
            .toList()
          ..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
    int payableOf(Bill b) {
      final rate = b.commissionRateBp ?? setup.commissionRateBp ?? 0;
      return b.actualPaise - Money.commissionPaise(b.actualPaise, rate);
    }

    final totalPayable = weekBills.fold<int>(0, (s, b) => s + payableOf(b));
    try {
      await Printing.layoutPdf(
        onLayout: (_) => BillPdf.buildStatement(
          title: 'Weekly Settlement Statement',
          periodLabel:
              '${Dates.date(start)} - ${Dates.date(start.add(const Duration(days: 6)))}',
          businessName: setup.businessName,
          branchLine: setup.pdfBranchLine,
          headers: const ['Bill No', 'Booked by', 'Actual', 'Courier payable'],
          rows: [
            for (final b in weekBills)
              [
                b.billNo,
                b.fromName,
                BillPdf.rupees(b.actualPaise),
                BillPdf.rupees(payableOf(b)),
              ],
          ],
          totalLabel: 'Total courier payable',
          totalText: BillPdf.rupees(totalPayable),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Could not open printing.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final bills = ref.watch(billsProvider);
    final expenses = ref.watch(expensesProvider);
    final week = ref.watch(weekMetricsProvider);
    final month = ref.watch(monthMetricsProvider);
    final aging = ref.watch(agingBucketsProvider);
    final mix = ref.watch(paymentMixProvider);
    final setup = ref.watch(setupControllerProvider);

    final dueBills = bills.where((bill) => bill.duePaise > 0).toList()
      ..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
    final paidBills = bills.where((bill) => bill.paidPaise > 0).toList()
      ..sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
    final dueTotal = dueBills.fold<int>(0, (sum, bill) => sum + bill.duePaise);
    final width = MediaQuery.sizeOf(context).width;
    final horizontal = width >= Sizes.mediumBreakpoint
        ? Space.xxl
        : width >= Sizes.compactBreakpoint
        ? Space.xl
        : Space.md;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, 120),
            sliver: SliverToBoxAdapter(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: Sizes.contentMax),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Money',
                                  style: theme.textTheme.headlineMedium
                                      ?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.8,
                                      ),
                                ),
                                Text(
                                  '${dueBills.length} bills due · '
                                  '${Money.format(dueTotal)} outstanding',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Add expense',
                            onPressed: () => showExpenseSheet(context, ref),
                            style: IconButton.styleFrom(
                              backgroundColor: theme.colorScheme.primary,
                              foregroundColor: theme.colorScheme.onPrimary,
                            ),
                            icon: const Icon(Icons.add_card_rounded, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      _MoneyHero(
                        dueTotal: dueTotal,
                        dueCount: dueBills.length,
                        weekPayable: week.courierPayablePaise,
                        commissionPaise: week.commissionPaise,
                        hasCommission: setup.hasCommission,
                        onCollect: dueBills.isEmpty
                            ? null
                            : () => showPaymentSheet(
                                context,
                                ref,
                                dueBills.first,
                              ),
                        onSetup: () => context.push('/more/business'),
                      ),
                      const SizedBox(height: Space.sm),
                      Wrap(
                        spacing: Space.xs,
                        runSpacing: Space.xs,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _printDuesStatement(
                              dueBills,
                              dueTotal,
                              setup.businessName,
                            ),
                            icon: const Icon(Icons.print_rounded, size: 18),
                            label: const Text('Print dues statement'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _printSettlementStatement(setup),
                            icon: const Icon(
                              Icons.account_balance_wallet_outlined,
                              size: 18,
                            ),
                            label: const Text('Print weekly settlement'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 48),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.lg),
                      AppSegmented<MoneyView>(
                        selected: _view,
                        onChanged: (value) => setState(() => _view = value),
                        segments: const [
                          AppSegment(
                            value: MoneyView.dues,
                            label: 'Dues',
                            icon: Icons.schedule_rounded,
                          ),
                          AppSegment(
                            value: MoneyView.payments,
                            label: 'Payments',
                            icon: Icons.payments_outlined,
                          ),
                          AppSegment(
                            value: MoneyView.expenses,
                            label: 'Expenses',
                            icon: Icons.receipt_outlined,
                          ),
                          AppSegment(
                            value: MoneyView.remittance,
                            label: 'Remit',
                            icon: Icons.price_check_outlined,
                          ),
                        ],
                      ),
                      const SizedBox(height: Space.md),
                      switch (_view) {
                        MoneyView.dues => _DuesView(
                          bills: dueBills,
                          aging: aging,
                        ),
                        MoneyView.payments => _PaymentsView(
                          bills: paidBills,
                          mix: mix,
                          month: month,
                        ),
                        MoneyView.expenses => _ExpensesView(
                          expenses: expenses,
                          month: month,
                          onAdd: () => showExpenseSheet(context, ref),
                        ),
                        MoneyView.remittance => const RemittanceView(),
                      },
                      const SizedBox(height: Space.xl),
                      AppCard(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: colors.infoSurface,
                                borderRadius: BorderRadius.circular(
                                  Radii.sm + 2,
                                ),
                              ),
                              child: Icon(
                                Icons.info_outline_rounded,
                                size: 20,
                                color: colors.info,
                              ),
                            ),
                            const SizedBox(width: Space.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Weekly remittance',
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    setup.hasCommission
                                        ? 'After commission, remit '
                                              '${Money.format(week.courierPayablePaise)} '
                                              'to the courier for this week. '
                                              'Amount-pending credit bills are '
                                              'left out until priced.'
                                        : 'Add the branch commission rate to see '
                                              'exactly what to remit each week.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MoneyHero extends StatelessWidget {
  const _MoneyHero({
    required this.dueTotal,
    required this.dueCount,
    required this.weekPayable,
    required this.commissionPaise,
    required this.hasCommission,
    required this.onCollect,
    required this.onSetup,
  });

  final int dueTotal;
  final int dueCount;
  final int weekPayable;
  final int commissionPaise;
  final bool hasCommission;
  final VoidCallback? onCollect;
  final VoidCallback onSetup;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        gradient: colors.heroGradient,
        borderRadius: BorderRadius.circular(Radii.xxl),
        boxShadow: [
          BoxShadow(
            color: colors.glow,
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'OUTSTANDING',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.heroMuted,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
              const SizedBox(width: Space.xs),
              StatusPill(
                label: dueCount == 0 ? 'Settled' : '$dueCount open',
                tone: dueCount == 0 ? PillTone.success : PillTone.warning,
                dense: true,
                icon: dueCount == 0
                    ? Icons.check_rounded
                    : Icons.schedule_rounded,
              ),
            ],
          ),
          const SizedBox(height: Space.xxs),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: MoneyText(
              dueTotal,
              style: theme.textTheme.displaySmall?.copyWith(
                color: colors.heroForeground,
                fontWeight: FontWeight.w800,
                letterSpacing: -1.4,
              ),
            ),
          ),
          Text(
            dueCount == 0
                ? 'Everything collected. Keep it up.'
                : 'From ${dueCount == 1 ? '1 customer' : '$dueCount customers'}',
            style: theme.textTheme.bodySmall?.copyWith(color: colors.heroMuted),
          ),
          const SizedBox(height: Space.md),
          Container(
            padding: const EdgeInsets.all(Space.sm),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(Radii.md),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _HeroMoneyFact(
                    label: 'Courier payable this week',
                    value: hasCommission
                        ? Money.format(weekPayable, compact: true)
                        : 'Add rate',
                  ),
                ),
                Container(
                  width: 1,
                  height: 28,
                  color: Colors.white.withValues(alpha: 0.16),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: Space.sm),
                    child: _HeroMoneyFact(
                      label: 'Commission this week',
                      value: hasCommission
                          ? Money.format(commissionPaise, compact: true)
                          : 'Not set',
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.md),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: onCollect,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: colors.heroEnd,
                    disabledBackgroundColor: Colors.white.withValues(
                      alpha: 0.18,
                    ),
                    disabledForegroundColor: colors.heroMuted,
                    minimumSize: const Size(0, 46),
                  ),
                  icon: const Icon(Icons.payments_outlined, size: 18),
                  label: Text(dueCount == 0 ? 'No dues' : 'Collect oldest'),
                ),
              ),
              if (!hasCommission) ...[
                const SizedBox(width: Space.xs),
                Expanded(
                  child: OutlinedButton(
                    onPressed: onSetup,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                      minimumSize: const Size(0, 46),
                    ),
                    child: const Text('Set rate'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMoneyFact extends StatelessWidget {
  const _HeroMoneyFact({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: theme.textTheme.titleMedium?.copyWith(
              color: colors.heroForeground,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          label,
          maxLines: 2,
          style: theme.textTheme.labelSmall?.copyWith(color: colors.heroMuted),
        ),
      ],
    );
  }
}

class _DuesView extends ConsumerWidget {
  const _DuesView({required this.bills, required this.aging});

  final List<Bill> bills;
  final List<AgingBucket> aging;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: 'Aging', subtitle: 'How long money has been owed'),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 720 ? 4 : 2;
            const gap = Space.xs;
            final width =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final bucket in aging)
                  SizedBox(
                    width: width,
                    child: AppCard(
                      padding: const EdgeInsets.all(Space.sm + 2),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            bucket.label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 2),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              Money.format(bucket.amountPaise, compact: true),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: bucket.amountPaise > 0
                                    ? colors.danger
                                    : theme.colorScheme.onSurface,
                              ),
                            ),
                          ),
                          Text(
                            '${bucket.count} bill${bucket.count == 1 ? '' : 's'}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: Space.lg),
        SectionHeader(
          title: 'Open dues',
          subtitle: bills.isEmpty
              ? 'Nothing outstanding'
              : 'Oldest first, so nothing slips',
        ),
        if (bills.isEmpty)
          const EmptyState(
            compact: true,
            title: 'All settled',
            message: 'Every bill has been collected in full. Nothing to chase.',
            icon: Icons.check_circle_outline_rounded,
          )
        else
          Column(
            children: [
              for (final bill in bills) ...[
                _DueTile(bill: bill),
                const SizedBox(height: Space.xs),
              ],
            ],
          ),
      ],
    );
  }
}

class _DueTile extends ConsumerWidget {
  const _DueTile({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final age = DateTime.now().difference(bill.bookingDate).inDays;
    return AppCard(
      padding: const EdgeInsets.all(Space.sm + 2),
      onTap: () => context.push('/bills/${bill.id}'),
      child: Column(
        children: [
          Row(
            children: [
              CustomerAvatar(name: displayUpper(bill.fromName), size: 38),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      displayUpper(bill.fromName),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                    Text(
                      '${bill.routeSummary} · ${bill.billNo}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: MoneyText(
                        bill.duePaise,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: colors.danger,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Text(
                      age == 0 ? 'Booked today' : '$age days old',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: age > 15
                            ? colors.danger
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Paid ${Money.format(bill.paidPaise)} of '
                  '${Money.format(bill.actualPaise)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: Space.xs),
              FilledButton.tonal(
                onPressed: () => showPaymentSheet(context, ref, bill),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 38),
                  padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                ),
                child: const Text('Collect'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentsView extends StatelessWidget {
  const _PaymentsView({
    required this.bills,
    required this.mix,
    required this.month,
  });

  final List<Bill> bills;
  final List<TrendPoint> mix;
  final BusinessMetrics month;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = mix.fold<int>(0, (sum, point) => sum + point.valuePaise);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                title: 'Collected this month',
                subtitle:
                    '${month.bookingCount} booking${month.bookingCount == 1 ? '' : 's'} booked',
              ),
              MoneyText(
                month.collectedPaise,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: Space.xxs),
              Text(
                '${(month.collectionRate * 100).round()}% of '
                '${Money.format(month.grossPaise)} booked value collected.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.sm),
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.pill),
                child: LinearProgressIndicator(
                  value: month.collectionRate,
                  minHeight: 8,
                  backgroundColor: context.palette.sunkenSurface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        SectionHeader(title: 'Payment mix', subtitle: 'By method'),
        if (mix.isEmpty)
          const EmptyState(
            compact: true,
            title: 'No payments yet',
            message: 'Payments recorded on bills will be grouped here.',
            icon: Icons.payments_outlined,
          )
        else
          AppCard(
            child: Column(
              children: [
                for (final point in mix) ...[
                  _BreakdownBar(
                    label: point.label,
                    value: point.valuePaise,
                    total: total,
                  ),
                  const SizedBox(height: Space.xs),
                ],
              ],
            ),
          ),
        const SizedBox(height: Space.lg),
        SectionHeader(
          title: 'Recent payments',
          subtitle: bills.isEmpty
              ? 'Nothing recorded'
              : '${bills.length} bills with money received',
        ),
        if (bills.isEmpty)
          const EmptyState(
            compact: true,
            title: 'No payments yet',
            message: 'Record a payment from any bill and it will appear here.',
            icon: Icons.payments_outlined,
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: Space.xxs,
            ),
            child: Column(
              children: [
                for (var index = 0; index < bills.length; index++) ...[
                  _PaymentRow(bill: bills[index]),
                  if (index != bills.length - 1)
                    Divider(height: 1, color: context.palette.outlineSoft),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(Radii.md),
      onTap: () => context.push('/bills/${bill.id}'),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.sm,
          vertical: Space.sm,
        ),
        child: Row(
          children: [
            CustomerAvatar(name: displayUpper(bill.fromName), size: 36),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayUpper(bill.fromName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    '${bill.paymentMethod} · ${Dates.relative(bill.bookingDate)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.xs),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: MoneyText(
                      bill.paidPaise,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: context.palette.success,
                      ),
                    ),
                  ),
                  StatusPill.payment(bill.paymentStatus, dense: true),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownBar extends StatelessWidget {
  const _BreakdownBar({
    required this.label,
    required this.value,
    required this.total,
  });

  final String label;
  final int value;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fraction = total == 0 ? 0.0 : (value / total).clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: Space.xs),
            MoneyText(
              value,
              style: theme.textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(Radii.pill),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: context.palette.sunkenSurface,
          ),
        ),
      ],
    );
  }
}

class _ExpensesView extends StatelessWidget {
  const _ExpensesView({
    required this.expenses,
    required this.month,
    required this.onAdd,
  });

  final List<Expense> expenses;
  final BusinessMetrics month;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final sorted = [...expenses]
      ..sort((a, b) => b.spentAt.compareTo(a.spentAt));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.dangerSurface,
                  borderRadius: BorderRadius.circular(Radii.md),
                ),
                child: Icon(
                  Icons.account_balance_wallet_outlined,
                  color: colors.danger,
                  size: 22,
                ),
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spent this month',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    MoneyText(
                      month.expensesPaise,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.tonal(
                onPressed: onAdd,
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 40),
                  padding: const EdgeInsets.symmetric(horizontal: Space.sm),
                ),
                child: const Text('Add'),
              ),
            ],
          ),
        ),
        const SizedBox(height: Space.lg),
        SectionHeader(
          title: 'Expense list',
          subtitle: sorted.isEmpty
              ? 'No expenses recorded'
              : '${sorted.length} recorded',
        ),
        if (sorted.isEmpty)
          const EmptyState(
            compact: true,
            title: 'No expenses yet',
            message:
                'Rent, salary, fuel and packaging can all be tracked here.',
            icon: Icons.receipt_outlined,
          )
        else
          AppCard(
            padding: const EdgeInsets.symmetric(
              horizontal: Space.sm,
              vertical: Space.xxs,
            ),
            child: Column(
              children: [
                for (var index = 0; index < sorted.length; index++) ...[
                  _ExpenseRow(expense: sorted[index]),
                  if (index != sorted.length - 1)
                    Divider(height: 1, color: colors.outlineSoft),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense});

  final Expense expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final icon = switch (expense.category) {
      ExpenseCategory.rent => Icons.home_work_outlined,
      ExpenseCategory.salary => Icons.badge_outlined,
      ExpenseCategory.fuel => Icons.local_gas_station_outlined,
      ExpenseCategory.packaging => Icons.inventory_2_outlined,
      ExpenseCategory.internet => Icons.wifi_rounded,
      ExpenseCategory.other => Icons.receipt_outlined,
    };
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.sm,
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: colors.dangerSurface,
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Icon(icon, size: 18, color: colors.danger),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  expense.note.isEmpty
                      ? displayUpper(expense.category.label)
                      : displayUpper(expense.note),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  '${displayUpper(expense.category.label)} · ${displayUpper(expense.method)} · '
                  '${Dates.date(expense.spentAt)}',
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
          MoneyText(
            expense.amountPaise,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shared add-expense sheet, reachable from Money and Home quick actions.
Future<void> showExpenseSheet(BuildContext context, WidgetRef ref) async {
  final amount = TextEditingController();
  final note = TextEditingController();
  final formKey = GlobalKey<FormState>();
  final messenger = ScaffoldMessenger.of(context);
  var category = ExpenseCategory.fuel;
  var method = 'Cash';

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
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Add expense', style: theme.textTheme.titleLarge),
                  const SizedBox(height: Space.md),
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: Space.xs,
                    children: [
                      for (final option in ExpenseCategory.values)
                        ChoiceChip(
                          label: Text(option.label),
                          selected: category == option,
                          onSelected: (_) {
                            Haptics.tap();
                            setState(() => category = option);
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  TextFormField(
                    controller: amount,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Amount *',
                      prefixText: '₹ ',
                    ),
                    validator: (value) {
                      final paise = Money.tryParseToPaise(value ?? '');
                      if (paise == null || paise <= 0) {
                        return 'Enter an amount above zero';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: Space.sm),
                  TextFormField(
                    controller: note,
                    inputFormatters: kUppercaseInputFormatters,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Note',
                      hintText: 'What was it for?',
                    ),
                  ),
                  const SizedBox(height: Space.sm),
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: Space.xs,
                    children: [
                      for (final option in const [
                        'Cash',
                        'UPI',
                        'Bank Transfer',
                        'Wallet',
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
                  FilledButton(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final paise = Money.tryParseToPaise(amount.text) ?? 0;
                      ref
                          .read(expensesProvider.notifier)
                          .add(
                            Expense(
                              id: 'e-${DateTime.now().microsecondsSinceEpoch}',
                              category: category,
                              amountPaise: paise,
                              spentAt: DateTime.now(),
                              method: method,
                              note: note.text.trim(),
                            ),
                          );
                      Haptics.success();
                      Navigator.of(sheetContext).pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            '${Money.format(paise)} ${category.label.toLowerCase()} '
                            'expense added.',
                          ),
                        ),
                      );
                    },
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(0, 52),
                    ),
                    child: const Text('Save expense'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );

  amount.dispose();
  note.dispose();
}
