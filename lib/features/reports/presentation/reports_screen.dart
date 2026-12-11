import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_segmented.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';

enum ReportPeriod { today, week, month, year }

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  var _period = ReportPeriod.month;

  ({DateTime from, DateTime to}) _range(ReportPeriod period, DateTime now) {
    return switch (period) {
      ReportPeriod.today => (
        from: Insights.startOfDay(now),
        to: Insights.startOfDay(now).add(const Duration(days: 1)),
      ),
      ReportPeriod.week => (
        from: Insights.startOfWeek(now),
        to: Insights.startOfWeek(now).add(const Duration(days: 7)),
      ),
      ReportPeriod.month => (
        from: Insights.startOfMonth(now),
        to: Insights.startOfMonth(DateTime(now.year, now.month + 1)),
      ),
      ReportPeriod.year => (
        from: Insights.startOfYear(now),
        to: Insights.startOfYear(DateTime(now.year + 1)),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final bills = ref.watch(billsProvider);
    final expenses = ref.watch(expensesProvider);
    final customers = ref.watch(customersProvider);
    final setup = ref.watch(setupControllerProvider);
    final now = DateTime.now();
    final range = _range(_period, now);
    final span = range.to.difference(range.from);
    final previousRange = (from: range.from.subtract(span), to: range.from);

    final metrics = Insights.compute(
      bills: bills,
      expenses: expenses,
      from: range.from,
      to: range.to,
      commissionRateBp: setup.commissionRateBp,
    );
    final previous = Insights.compute(
      bills: bills,
      expenses: expenses,
      from: previousRange.from,
      to: previousRange.to,
      commissionRateBp: setup.commissionRateBp,
    );

    final scopedBills = bills
        .where(
          (bill) =>
              !bill.bookingDate.isBefore(range.from) &&
              bill.bookingDate.isBefore(range.to),
        )
        .toList();
    final cities = <String, int>{};
    for (final bill in scopedBills) {
      cities.update(
        bill.toCity,
        (value) => value + bill.actualPaise,
        ifAbsent: () => bill.actualPaise,
      );
    }
    final topCities = cities.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            tooltip: 'Export CSV',
            onPressed: () => _export(context, 'CSV'),
            icon: const Icon(Icons.table_view_outlined, size: 20),
          ),
          IconButton(
            tooltip: 'Export PDF',
            onPressed: () => _export(context, 'PDF'),
            icon: const Icon(Icons.picture_as_pdf_outlined, size: 20),
          ),
          const SizedBox(width: Space.xxs),
        ],
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(
                Space.md,
                Space.md,
                Space.md,
                80,
              ),
              sliver: SliverToBoxAdapter(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1080),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppSegmented<ReportPeriod>(
                          selected: _period,
                          onChanged: (value) {
                            Haptics.tap();
                            setState(() => _period = value);
                          },
                          segments: const [
                            AppSegment(
                              value: ReportPeriod.today,
                              label: 'Today',
                            ),
                            AppSegment(value: ReportPeriod.week, label: 'Week'),
                            AppSegment(
                              value: ReportPeriod.month,
                              label: 'Month',
                            ),
                            AppSegment(value: ReportPeriod.year, label: 'Year'),
                          ],
                        ),
                        const SizedBox(height: Space.md),
                        if (!setup.hasCommission) ...[
                          AppCard(
                            borderColor: colors.warning.withValues(alpha: 0.3),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.percent_rounded,
                                  color: colors.warning,
                                  size: 20,
                                ),
                                const SizedBox(width: Space.sm),
                                Expanded(
                                  child: Text(
                                    'Commission and net profit need your branch '
                                    'rate. CourierDesk will not guess it.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () =>
                                      context.push('/more/business'),
                                  child: const Text('Set rate'),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: Space.md),
                        ],
                        _SummaryCard(
                          metrics: metrics,
                          previous: previous,
                          period: _period,
                        ),
                        const SizedBox(height: Space.md),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final columns = constraints.maxWidth >= 760 ? 3 : 2;
                            const gap = Space.xs;
                            final width =
                                (constraints.maxWidth - gap * (columns - 1)) /
                                columns;
                            final tiles = [
                              MetricTile(
                                label: 'Gross bookings',
                                icon: Icons.receipt_long_outlined,
                                value: MoneyText(
                                  metrics.grossPaise,
                                  compact: true,
                                ),
                                caption: '${metrics.billCount} bills',
                              ),
                              MetricTile(
                                label: 'Collected',
                                icon: Icons.payments_outlined,
                                tone: colors.success,
                                value: MoneyText(
                                  metrics.collectedPaise,
                                  compact: true,
                                ),
                                caption:
                                    '${(metrics.collectionRate * 100).round()}% of bookings',
                              ),
                              MetricTile(
                                label: 'Outstanding',
                                icon: Icons.schedule_rounded,
                                tone: colors.danger,
                                value: MoneyText(
                                  metrics.outstandingPaise,
                                  compact: true,
                                ),
                                caption: metrics.outstandingPaise == 0
                                    ? 'All settled'
                                    : 'Still to collect',
                              ),
                              MetricTile(
                                label: 'Commission',
                                icon: Icons.percent_rounded,
                                tone: colors.success,
                                value: setup.hasCommission
                                    ? MoneyText(
                                        metrics.commissionPaise,
                                        compact: true,
                                      )
                                    : Text(
                                        'Not set',
                                        style: theme.textTheme.titleMedium,
                                      ),
                                caption: setup.hasCommission
                                    ? 'Branch share'
                                    : 'Add your rate',
                                onTap: setup.hasCommission
                                    ? null
                                    : () => context.push('/more/business'),
                              ),
                              MetricTile(
                                label: 'Expenses',
                                icon: Icons.receipt_outlined,
                                tone: colors.danger,
                                value: MoneyText(
                                  metrics.expensesPaise,
                                  compact: true,
                                ),
                                caption: 'This period',
                              ),
                              MetricTile(
                                label: 'Net profit',
                                icon: Icons.trending_up_rounded,
                                tone: metrics.netProfitPaise >= 0
                                    ? colors.success
                                    : colors.danger,
                                value: MoneyText(
                                  metrics.netProfitPaise,
                                  compact: true,
                                ),
                                caption: 'Commission minus expenses',
                              ),
                            ];
                            return Wrap(
                              spacing: gap,
                              runSpacing: gap,
                              children: [
                                for (final tile in tiles)
                                  SizedBox(width: width, child: tile),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: Space.xl),
                        SectionHeader(
                          title: 'Daily bookings',
                          subtitle: _periodLabel(_period, range),
                        ),
                        _TrendChart(
                          points: Insights.dailyTrend(
                            bills,
                            days: switch (_period) {
                              ReportPeriod.today => 7,
                              ReportPeriod.week => 7,
                              ReportPeriod.month => 14,
                              ReportPeriod.year => 12,
                            },
                          ),
                        ),
                        const SizedBox(height: Space.xl),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= 760;
                            final aging = _AgingCard(
                              buckets: Insights.aging(bills, asOf: range.to),
                            );
                            final sources = _BreakdownCard(
                              title: 'Booking sources',
                              subtitle: 'Where the work came from',
                              points: Insights.sourceBreakdown(scopedBills),
                            );
                            if (!wide) {
                              return Column(
                                children: [
                                  aging,
                                  const SizedBox(height: Space.md),
                                  sources,
                                ],
                              );
                            }
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: aging),
                                const SizedBox(width: Space.md),
                                Expanded(child: sources),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: Space.xl),
                        SectionHeader(
                          title: 'Top destinations',
                          subtitle: 'By booking value',
                        ),
                        if (topCities.isEmpty)
                          const EmptyState(
                            compact: true,
                            title: 'No bookings this period',
                            message:
                                'Pick another period or book the first parcel.',
                            icon: Icons.insights_outlined,
                          )
                        else
                          AppCard(
                            child: Column(
                              children: [
                                for (
                                  var index = 0;
                                  index < topCities.take(5).length;
                                  index++
                                )
                                  _RankRow(
                                    rank: index + 1,
                                    label: topCities[index].key,
                                    value: topCities[index].value,
                                    total: metrics.grossPaise,
                                  ),
                              ],
                            ),
                          ),
                        const SizedBox(height: Space.xl),
                        SectionHeader(
                          title: 'Customers to follow up',
                          subtitle: 'Largest outstanding balances',
                        ),
                        _TopCustomers(
                          customers: Insights.topCustomers(customers),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _periodLabel(
    ReportPeriod period,
    ({DateTime from, DateTime to}) range,
  ) {
    return switch (period) {
      ReportPeriod.today => Dates.date(range.from),
      ReportPeriod.week =>
        '${Dates.date(range.from)} – '
            '${Dates.date(range.to.subtract(const Duration(days: 1)))}',
      ReportPeriod.month => Dates.month(range.from),
      ReportPeriod.year => '${range.from.year}',
    };
  }

  void _export(BuildContext context, String format) {
    Haptics.tap();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$format export arrives with the database in Phase 1. '
          'The figures on screen are ready for it.',
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.metrics,
    required this.previous,
    required this.period,
  });

  final BusinessMetrics metrics;
  final BusinessMetrics previous;
  final ReportPeriod period;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final delta = metrics.grossPaise - previous.grossPaise;
    final deltaLabel = previous.grossPaise == 0
        ? 'No earlier data'
        : '${delta >= 0 ? '+' : '−'}'
              '${((delta.abs() / previous.grossPaise) * 100).round()}% vs previous';

    return AppCard(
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
                      'Collected',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: MoneyText(
                        metrics.collectedPaise,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.xs),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Space.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: delta >= 0
                        ? colors.successSurface
                        : colors.dangerSurface,
                    borderRadius: BorderRadius.circular(Radii.pill),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        delta >= 0
                            ? Icons.trending_up_rounded
                            : Icons.trending_down_rounded,
                        size: 14,
                        color: delta >= 0 ? colors.success : colors.danger,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          deltaLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: delta >= 0 ? colors.success : colors.danger,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.xs),
          Text(
            'Gross bookings ${Money.format(metrics.grossPaise)} · '
            '${metrics.billCount} bills · '
            '${(metrics.collectionRate * 100).round()}% collected',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Space.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(Radii.pill),
            child: LinearProgressIndicator(
              value: metrics.collectionRate,
              minHeight: 8,
              backgroundColor: colors.sunkenSurface,
              valueColor: AlwaysStoppedAnimation(
                metrics.collectionRate >= 0.9 ? colors.success : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.points});

  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    if (points.isEmpty) {
      return const EmptyState(
        compact: true,
        title: 'Nothing to chart yet',
        message: 'Book a bill and the daily trend will appear here.',
        icon: Icons.bar_chart_rounded,
      );
    }
    final maxValue = points.fold<int>(
      0,
      (value, point) => point.valuePaise > value ? point.valuePaise : value,
    );
    final interval = points.length > 8 ? 2 : 1;

    return AppCard(
      child: SizedBox(
        height: 190,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return BarChart(
              BarChartData(
                maxY: (maxValue * 1.25).clamp(1, double.infinity),
                alignment: BarChartAlignment.spaceAround,
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => theme.colorScheme.inverseSurface,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        Money.format(rod.toY.round(), compact: true),
                        theme.textTheme.labelSmall!.copyWith(
                          color: theme.colorScheme.onInverseSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  leftTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  topTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 26,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= points.length) {
                          return const SizedBox.shrink();
                        }
                        if (index % interval != 0) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          space: 6,
                          child: Text(
                            points[index].label,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var index = 0; index < points.length; index++)
                    BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: points[index].valuePaise.toDouble(),
                          width: constraints.maxWidth < 420 ? 12 : 18,
                          borderRadius: BorderRadius.circular(6),
                          gradient: LinearGradient(
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                            colors: [
                              theme.colorScheme.primary,
                              Color.lerp(
                                theme.colorScheme.primary,
                                Colors.white,
                                0.35,
                              )!,
                            ],
                          ),
                          backDrawRodData: BackgroundBarChartRodData(
                            show: true,
                            toY: (maxValue * 1.25).clamp(1, double.infinity),
                            color: colors.sunkenSurface,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AgingCard extends StatelessWidget {
  const _AgingCard({required this.buckets});

  final List<AgingBucket> buckets;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final total = buckets.fold<int>(
      0,
      (sum, bucket) => sum + bucket.amountPaise,
    );
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Dues aging',
            subtitle: '${Money.format(total)} outstanding',
          ),
          for (final bucket in buckets) ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    bucket.label,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  '${bucket.count} · ',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: MoneyText(
                      bucket.amountPaise,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: bucket.amountPaise > 0
                            ? colors.danger
                            : theme.colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.pill),
              child: LinearProgressIndicator(
                value: total == 0
                    ? 0
                    : (bucket.amountPaise / total).clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: colors.sunkenSurface,
              ),
            ),
            const SizedBox(height: Space.sm),
          ],
        ],
      ),
    );
  }
}

class _BreakdownCard extends StatelessWidget {
  const _BreakdownCard({
    required this.title,
    required this.subtitle,
    required this.points,
  });

  final String title;
  final String subtitle;
  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = points.fold<int>(0, (sum, point) => sum + point.valuePaise);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(title: title, subtitle: subtitle),
          if (points.isEmpty)
            Text(
              'No data in this period.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          else
            for (final point in points) ...[
              Row(
                children: [
                  Expanded(
                    child: Text(
                      point.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  MoneyText(
                    point.valuePaise,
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
                  value: total == 0
                      ? 0
                      : (point.valuePaise / total).clamp(0.0, 1.0),
                  minHeight: 6,
                  backgroundColor: context.palette.sunkenSurface,
                ),
              ),
              const SizedBox(height: Space.sm),
            ],
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.rank,
    required this.label,
    required this.value,
    required this.total,
  });

  final int rank;
  final String label;
  final int value;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Text(
              '$rank',
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: Space.xs),
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  total == 0 ? '0%' : '${((value / total) * 100).round()}%',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: Space.sm),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: MoneyText(
                      value,
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopCustomers extends StatelessWidget {
  const _TopCustomers({required this.customers});

  final List<Customer> customers;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final due = customers
        .where((customer) => customer.outstandingPaise > 0)
        .toList();
    if (due.isEmpty) {
      return const EmptyState(
        compact: true,
        title: 'No customer dues',
        message: 'Every customer account is settled.',
        icon: Icons.people_outline_rounded,
      );
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.sm,
        vertical: Space.xxs,
      ),
      child: Column(
        children: [
          for (var index = 0; index < due.length; index++) ...[
            InkWell(
              borderRadius: BorderRadius.circular(Radii.md),
              onTap: () => context.push('/customers/${due[index].id}'),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.sm,
                  vertical: Space.sm,
                ),
                child: Row(
                  children: [
                    CustomerAvatar(
                      name: due[index].name,
                      customer: due[index],
                      size: 36,
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            due[index].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall,
                          ),
                          Text(
                            '${due[index].billCount} bills · '
                            'last ${Dates.relative(due[index].lastBooking)}',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: MoneyText(
                          due[index].outstandingPaise,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: context.palette.danger,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (index != due.length - 1)
              Divider(height: 1, color: context.palette.outlineSoft),
          ],
        ],
      ),
    );
  }
}
