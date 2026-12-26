import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/customer_avatar.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../../core/widgets/money_text.dart';
import '../../../core/widgets/section_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(setupControllerProvider);
    final today = ref.watch(todayMetricsProvider);
    final month = ref.watch(monthMetricsProvider);
    final attention = ref.watch(attentionBillsProvider);
    final trend = ref.watch(weekdayTrendProvider);
    final expenses = ref.watch(expensesProvider);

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
                      _GreetingHeader(businessName: setup.businessName),
                      const SizedBox(height: Space.lg),
                      _HeroCard(today: today, monthly: month),
                      const SizedBox(height: Space.xl),
                      _QuickActions(),
                      const SizedBox(height: Space.xl),
                      if (!setup.hasCommission) ...[
                        _CommissionBanner(),
                        const SizedBox(height: Space.xl),
                      ],
                      _MetricsSection(
                        month: month,
                        expenses: expenses,
                        outstanding: attention.fold<int>(
                          0,
                          (sum, bill) => sum + bill.duePaise,
                        ),
                      ),
                      const SizedBox(height: Space.xl),
                      SectionHeader(
                        title: 'Last 7 days',
                        subtitle: 'Bookings by day',
                      ),
                      _TrendCard(points: trend),
                      const SizedBox(height: Space.xl),
                      SectionHeader(
                        title: 'Needs attention',
                        subtitle: attention.isEmpty
                            ? 'No pending dues'
                            : '${attention.length} bill${attention.length == 1 ? '' : 's'} with money due',
                        actionLabel: attention.isEmpty ? null : 'All dues',
                        onAction: () => context.go('/money'),
                      ),
                      if (attention.isEmpty)
                        AppCard(
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: context.palette.success,
                              ),
                              const SizedBox(width: Space.sm),
                              Expanded(
                                child: Text(
                                  'Every bill is settled. Nice work.',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        Column(
                          children: [
                            for (final bill in attention.take(3)) ...[
                              _AttentionTile(bill: bill),
                              const SizedBox(height: Space.xs),
                            ],
                          ],
                        ),
                      const SizedBox(height: Space.xl),
                      SectionHeader(
                        title: 'Recent activity',
                        subtitle: 'Bills, payments and updates',
                        actionLabel: 'Bills',
                        onAction: () => context.go('/bills'),
                      ),
                      _ActivityList(items: const []),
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

class _GreetingHeader extends ConsumerWidget {
  const _GreetingHeader({required this.businessName});

  final String businessName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(syncEngineProvider);
    final colors = context.palette;
    final (syncIcon, syncBadge, syncBadgeColor) = switch (sync.phase) {
      SyncPhase.signedOut => (Icons.cloud_off_outlined, false, colors.danger),
      SyncPhase.syncing => (Icons.cloud_sync_rounded, false, colors.danger),
      SyncPhase.failed => (Icons.cloud_off_rounded, true, colors.danger),
      SyncPhase.idle => (
        Icons.cloud_done_rounded,
        sync.conflicts > 0 || sync.pendingOps > 0,
        sync.conflicts > 0 ? colors.danger : colors.warning,
      ),
    };
    final theme = Theme.of(context);
    final now = DateTime.now();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Dates.greeting(),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                displayUpper(businessName),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.6,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                Dates.day(now),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: Space.sm),
        _HeaderAction(
          icon: syncIcon,
          tooltip: 'Cloud sync',
          badge: syncBadge,
          badgeColor: syncBadgeColor,
          onTap: () => context.push('/more/cloud-sync'),
        ),
        const SizedBox(width: Space.xxs),
        _HeaderAction(
          icon: Icons.search_rounded,
          tooltip: 'Search',
          onTap: () =>
              showSearch(context: context, delegate: _DemoSearchDelegate()),
        ),
        const SizedBox(width: Space.xxs),
        _HeaderAction(
          icon: Icons.notifications_none_rounded,
          tooltip: 'Notifications',
          badge: true,
          onTap: () => context.push('/more/notifications'),
        ),
      ],
    );
  }
}

class _HeaderAction extends StatelessWidget {
  const _HeaderAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.badge = false,
    this.badgeColor,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool badge;
  final Color? badgeColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            onPressed: onTap,
            style: IconButton.styleFrom(
              backgroundColor: theme.colorScheme.surfaceContainerLow,
              side: BorderSide(color: context.palette.outlineSoft),
            ),
            icon: Icon(icon, size: 21),
          ),
          if (badge)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: badgeColor ?? context.palette.danger,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.colorScheme.surfaceContainerLow,
                    width: 1.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.today, required this.monthly});

  final BusinessMetrics today;
  final BusinessMetrics monthly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;

    return DecoratedBox(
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.xxl),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -60,
              child: _GlowOrb(size: 200, opacity: 0.10),
            ),
            Positioned(
              right: 40,
              bottom: -70,
              child: _GlowOrb(size: 150, opacity: 0.07),
            ),
            Padding(
              padding: const EdgeInsets.all(Space.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.xs + 2,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(Radii.pill),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.today_rounded,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Today',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: Text(
                          '${today.bookingCount} booking${today.bookingCount == 1 ? '' : 's'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colors.heroMuted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.md),
                  Text(
                    'Collected today',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.heroMuted,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: Space.xxs),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: MoneyText(
                      today.collectedPaise,
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: colors.heroForeground,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStat(
                          label: 'Booked',
                          value: Money.format(today.grossPaise, compact: true),
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 28,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: Space.md),
                          child: _HeroStat(
                            label: 'Commission this month',
                            value: Money.format(
                              monthly.commissionPaise,
                              compact: true,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.lg),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Haptics.tap();
                            context.push('/bills/new');
                          },
                          style: FilledButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: colors.heroEnd,
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('New bill'),
                        ),
                      ),
                      const SizedBox(width: Space.xs),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => context.push('/more/reports'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: BorderSide(
                              color: Colors.white.withValues(alpha: 0.4),
                            ),
                            minimumSize: const Size(0, 48),
                          ),
                          icon: const Icon(Icons.insights_rounded, size: 18),
                          label: const Text('Reports'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlowOrb extends StatelessWidget {
  const _GlowOrb({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: opacity),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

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
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: colors.heroForeground,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(color: colors.heroMuted),
        ),
      ],
    );
  }
}

class _QuickActions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final actions = <_QuickActionData>[
      _QuickActionData(
        label: 'New bill',
        icon: Icons.add_rounded,
        route: '/bills/new',
      ),
      _QuickActionData(
        label: 'Payment',
        icon: Icons.payments_outlined,
        route: '/money',
      ),
      _QuickActionData(
        label: 'Tracking',
        icon: Icons.local_shipping_outlined,
        route: '/bills',
      ),
      _QuickActionData(
        label: 'Complaint',
        icon: Icons.support_agent_outlined,
        route: '/more/complaints',
      ),
      _QuickActionData(
        label: 'Expense',
        icon: Icons.receipt_outlined,
        route: '/money',
      ),
    ];

    final textScale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0);
    final tileHeight = 96 + (textScale - 1) * 48;

    return SizedBox(
      height: tileHeight,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: actions.length,
        separatorBuilder: (_, _) => const SizedBox(width: Space.xs),
        itemBuilder: (context, index) {
          final action = actions[index];
          final theme = Theme.of(context);
          return SizedBox(
            width: 96,
            child: Material(
              color: Colors.transparent,
              child: Ink(
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(Radii.lg),
                  border: Border.all(color: context.palette.outlineSoft),
                ),
                child: InkWell(
                  onTap: () {
                    Haptics.tap();
                    context.push(action.route);
                  },
                  borderRadius: BorderRadius.circular(Radii.lg),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Space.xxs,
                      vertical: Space.sm,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primaryContainer,
                            borderRadius: BorderRadius.circular(Radii.sm + 2),
                          ),
                          child: Icon(
                            action.icon,
                            size: 18,
                            color: theme.colorScheme.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(height: Space.xs),
                        Text(
                          action.label,
                          maxLines: 2,
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _QuickActionData {
  const _QuickActionData({
    required this.label,
    required this.icon,
    required this.route,
  });

  final String label;
  final IconData icon;
  final String route;
}

class _CommissionBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return AppCard(
      borderColor: colors.warning.withValues(alpha: 0.3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: colors.warningSurface,
              borderRadius: BorderRadius.circular(Radii.sm + 2),
            ),
            child: Icon(Icons.percent_rounded, color: colors.warning, size: 20),
          ),
          const SizedBox(width: Space.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Set your commission rate',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  'Reports stay honest until you tell us the branch percentage. '
                  'We will never guess it.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: Space.xs),
                TextButton(
                  onPressed: () => context.push('/more/business'),
                  style: TextButton.styleFrom(
                    foregroundColor: colors.warning,
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 36),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('Set up now'),
                      SizedBox(width: 2),
                      Icon(Icons.arrow_forward_rounded, size: 15),
                    ],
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

class _MetricsSection extends StatelessWidget {
  const _MetricsSection({
    required this.month,
    required this.expenses,
    required this.outstanding,
  });

  final BusinessMetrics month;
  final List<Expense> expenses;
  final int outstanding;

  @override
  Widget build(BuildContext context) {
    final colors = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'This month',
          subtitle: Dates.month(DateTime.now()),
          actionLabel: 'Reports',
          onAction: () => context.push('/more/reports'),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 760
                ? 4
                : constraints.maxWidth >= 460
                ? 2
                : 2;
            const gap = Space.xs;
            final tileWidth =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            final tiles = [
              MetricTile(
                label: 'Gross bookings',
                icon: Icons.receipt_long_outlined,
                value: MoneyText(month.grossPaise, compact: true),
                caption:
                    '${month.bookingCount} booking${month.bookingCount == 1 ? '' : 's'}',
              ),
              MetricTile(
                label: 'Outstanding',
                icon: Icons.schedule_rounded,
                tone: colors.danger,
                value: MoneyText(outstanding, compact: true),
                caption: outstanding == 0 ? 'All settled' : 'Needs follow-up',
              ),
              MetricTile(
                label: 'Commission',
                icon: Icons.percent_rounded,
                tone: colors.success,
                value: MoneyText(month.commissionPaise, compact: true),
                caption: 'Earned this month',
              ),
              MetricTile(
                label: 'Net profit',
                icon: Icons.trending_up_rounded,
                tone: month.netProfitPaise >= 0
                    ? colors.success
                    : colors.danger,
                value: MoneyText(month.netProfitPaise, compact: true),
                caption:
                    '${Money.format(month.expensesPaise, compact: true)} expenses',
              ),
            ];
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final tile in tiles)
                  SizedBox(width: tileWidth, child: tile),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.points});

  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final maxValue = points.fold<int>(
      0,
      (value, point) => point.valuePaise > value ? point.valuePaise : value,
    );
    final total = points.fold<int>(0, (sum, point) => sum + point.valuePaise);

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        Space.md,
        Space.md,
        Space.md,
        Space.sm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Weekly bookings',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: Space.xs),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: MoneyText(
                    total,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Space.md),
          SizedBox(
            height: 150,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final interval = constraints.maxWidth < 420 ? 2 : 1;
                return BarChart(
                  BarChartData(
                    maxY: (maxValue * 1.25).clamp(1, double.infinity),
                    alignment: BarChartAlignment.spaceAround,
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                    barTouchData: BarTouchData(
                      enabled: true,
                      touchTooltipData: BarTouchTooltipData(
                        getTooltipColor: (_) =>
                            theme.colorScheme.inverseSurface,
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
                              width: 18,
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
                                toY: (maxValue * 1.25).clamp(
                                  1,
                                  double.infinity,
                                ),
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
        ],
      ),
    );
  }
}

class _AttentionTile extends StatelessWidget {
  const _AttentionTile({required this.bill});

  final Bill bill;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final age = DateTime.now().difference(bill.bookingDate).inDays;
    return AppCard(
      padding: const EdgeInsets.all(Space.sm + 2),
      onTap: () {
        Haptics.tap();
        context.push('/bills/${bill.id}');
      },
      child: Row(
        children: [
          CustomerAvatar(name: displayUpper(bill.fromName), size: 42),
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
                const SizedBox(height: 1),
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
                      color: context.palette.danger,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  age == 0 ? 'Today' : '$age days old',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: age > 15
                        ? context.palette.danger
                        : theme.colorScheme.onSurfaceVariant,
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

class _ActivityList extends StatelessWidget {
  const _ActivityList({required this.items});

  final List<ActivityItem> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.palette;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.xs,
      ),
      child: Column(
        children: [
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.md),
              child: Text(
                'No activity yet',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          for (var index = 0; index < items.length; index++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.xs + 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _activityColor(
                        items[index].kind,
                        colors,
                        theme,
                      ).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: Icon(
                      _activityIcon(items[index].kind),
                      size: 17,
                      color: _activityColor(items[index].kind, colors, theme),
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          items[index].title,
                          maxLines: 2,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          items[index].subtitle,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (items[index].amountPaise != null)
                        MoneyText(
                          items[index].amountPaise!,
                          style: theme.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      Text(
                        Dates.time(items[index].occurredAt),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (index != items.length - 1)
              Divider(height: 1, color: colors.outlineSoft),
          ],
        ],
      ),
    );
  }

  IconData _activityIcon(ActivityKind kind) => switch (kind) {
    ActivityKind.bill => Icons.receipt_long_outlined,
    ActivityKind.payment => Icons.payments_outlined,
    ActivityKind.shipment => Icons.local_shipping_outlined,
    ActivityKind.complaint => Icons.support_agent_outlined,
    ActivityKind.expense => Icons.account_balance_wallet_outlined,
  };

  Color _activityColor(
    ActivityKind kind,
    AppPaletteColors colors,
    ThemeData theme,
  ) => switch (kind) {
    ActivityKind.bill => theme.colorScheme.primary,
    ActivityKind.payment => colors.success,
    ActivityKind.shipment => colors.info,
    ActivityKind.complaint => colors.warning,
    ActivityKind.expense => colors.danger,
  };
}

class _DemoSearchDelegate extends SearchDelegate<void> {
  _DemoSearchDelegate() : super(searchFieldLabel: 'Search bills and customers');

  @override
  List<Widget>? buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        onPressed: () => query = '',
        icon: const Icon(Icons.close_rounded),
      ),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back_rounded),
  );

  @override
  Widget buildResults(BuildContext context) => _results(context);

  @override
  Widget buildSuggestions(BuildContext context) => _results(context);

  Widget _results(BuildContext context) {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) {
      return const Center(child: Text('Type a name, phone or bill'));
    }
    final bills = ProviderScope.containerOf(context)
        .read(billsProvider)
        .where((bill) {
          return bill.fromName.toLowerCase().contains(term) ||
              bill.toName.toLowerCase().contains(term) ||
              bill.billNo.toLowerCase().contains(term) ||
              (bill.awb ?? '').toLowerCase().contains(term) ||
              bill.fromPhone.replaceAll(' ', '').contains(term);
        })
        .toList();
    if (bills.isEmpty) {
      return const Center(child: Text('Nothing found'));
    }
    return ListView.separated(
      itemCount: bills.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final bill = bills[index];
        return ListTile(
          leading: CustomerAvatar(name: displayUpper(bill.fromName), size: 40),
          title: Text(displayUpper(bill.fromName)),
          subtitle: Text('${bill.routeSummary} · ${bill.billNo}'),
          trailing: MoneyText(
            bill.actualPaise,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          onTap: () {
            close(context, null);
            context.push('/bills/${bill.id}');
          },
        );
      },
    );
  }
}
