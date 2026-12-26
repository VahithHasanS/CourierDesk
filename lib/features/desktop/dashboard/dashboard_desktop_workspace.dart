import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/insights.dart';
import '../../../core/demo/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/desktop/ledger_page.dart';
import '../bills/bill_composer_sheet.dart';

/// Sections of the desktop dashboard that can be hidden.
enum DashboardSection {
  kpis('Summary'),
  trend('Revenue trend'),
  attention('Needs attention'),
  health('Health'),
  activity('Recent activity'),
  quickActions('Quick actions');

  const DashboardSection(this.label);

  final String label;
}

/// Desktop dashboard: the branch at a glance across the full window width.
///
/// Every figure comes from [Insights] (the same source as mobile Home and
/// Reports). Section visibility is a desktop layout preference, persisted in
/// `UiPreferences` and never synced.
class DashboardDesktopWorkspace extends ConsumerStatefulWidget {
  const DashboardDesktopWorkspace({super.key});

  @override
  ConsumerState<DashboardDesktopWorkspace> createState() =>
      _DashboardDesktopWorkspaceState();
}

class _DashboardDesktopWorkspaceState
    extends ConsumerState<DashboardDesktopWorkspace> {
  late Set<DashboardSection> _hidden;

  @override
  void initState() {
    super.initState();
    final raw = ref.read(uiPreferencesProvider).hiddenDashboardSections();
    _hidden = {
      for (final section in DashboardSection.values)
        if (raw.contains(section.name)) section,
    };
  }

  Future<void> _customise(Set<DashboardSection> hidden) async {
    final result = await showDialog<Set<DashboardSection>>(
      context: context,
      builder: (context) {
        var current = {...hidden};
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: const Text('Dashboard sections'),
            content: SizedBox(
              width: 360,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final section in DashboardSection.values)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(section.label),
                      value: !current.contains(section),
                      onChanged: (visible) => setState(() {
                        if (visible ?? false) {
                          current.remove(section);
                        } else {
                          current.add(section);
                        }
                      }),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(hidden),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(current),
                child: const Text('Apply'),
              ),
            ],
          ),
        );
      },
    );
    if (result == null) return;
    setState(() => _hidden = result);
    // Persist after the UI update: a slow store must not delay the layout.
    unawaited(
      ref.read(uiPreferencesProvider).setHiddenDashboardSections({
        for (final section in result) section.name,
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final setup = ref.watch(setupControllerProvider);
    final bills = ref.watch(billsProvider);
    final expenses = ref.watch(expensesProvider);
    final payments = ref.watch(paymentsProvider);
    final openComplaints = ref.watch(openComplaintsProvider);
    final complaints = ref.watch(complaintsProvider);
    final sync = ref.watch(syncEngineProvider);
    final hidden = _hidden;

    final now = DateTime.now();
    final from = DateTime(now.year, now.month);
    final to = DateTime(now.year, now.month + 1);
    final metrics = Insights.compute(
      bills: bills,
      expenses: expenses,
      from: from,
      to: to,
      commissionRateBp: setup.commissionRateBp,
    );
    final previous = Insights.compute(
      bills: bills,
      expenses: expenses,
      from: DateTime(now.year, now.month - 1),
      to: from,
      commissionRateBp: setup.commissionRateBp,
    );
    final trend = Insights.dailyTrend(bills, days: 14);
    final overdue = bills.where((bill) => bill.duePaise > 0).toList()
      ..sort((a, b) => a.bookingDate.compareTo(b.bookingDate));
    final pending = bills.where((bill) => !bill.actualKnown).length;
    final activity = recentDashboardActivity(
      bills: bills,
      payments: payments,
      complaints: complaints,
      expenses: expenses,
    );
    final collectedToday = payments
        .where(
          (payment) =>
              payment.paidAt.year == now.year &&
              payment.paidAt.month == now.month &&
              payment.paidAt.day == now.day,
        )
        .fold<int>(0, (sum, payment) => sum + payment.amountPaise);

    Widget section(DashboardSection value, Widget child) =>
        hidden.contains(value) ? const SizedBox.shrink() : child;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        Space.lg,
        Space.lg,
        Space.lg,
        Space.xxl,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: LedgerSheet(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Ledger masthead (standalone desktop redesign pilot):
                // printed-page heading over a rule, no card chrome.
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Branch overview',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: Space.xxs),
                          Text(
                            'Dashboard',
                            style: theme.textTheme.headlineMedium?.copyWith(
                              fontSize: 32,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: Space.xxs),
                          Text(
                            '${displayUpper(setup.businessName)} · ${Dates.date(now)} · '
                            '${Money.format(collectedToday)} collected today',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: Space.md),
                    Flexible(
                      child: Wrap(
                        spacing: Space.xs,
                        runSpacing: Space.xs,
                        alignment: WrapAlignment.end,
                        children: [
                          FilledButton.icon(
                            onPressed: () => showBillComposerSheet(context),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('New bill'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => showBillComposerSheet(
                              context,
                              kind: BillKind.bulk,
                            ),
                            icon: const Icon(Icons.add_rounded, size: 16),
                            label: const Text('New bulk bill'),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _customise(hidden),
                            icon: const Icon(Icons.tune_rounded, size: 16),
                            label: const Text('Customise'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: Space.md),
                Divider(
                  height: 1,
                  thickness: 1,
                  color: DesktopTheme.of(context).ruleColor,
                ),
                if (!setup.hasCommission) ...[
                  const SizedBox(height: Space.lg),
                  const _CommissionBanner(),
                ],
                const SizedBox(height: Space.lg),
                section(
                  DashboardSection.kpis,
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.sm,
                    children: [
                      _Kpi(
                        label: 'Booked this month',
                        value: Money.format(metrics.grossPaise),
                        caption: _delta(
                          metrics.grossPaise,
                          previous.grossPaise,
                        ),
                        icon: Icons.trending_up_rounded,
                        hero: true,
                      ),
                      _Kpi(
                        label: 'Collected',
                        value: Money.format(metrics.collectedPaise),
                        caption:
                            '${_delta(metrics.collectedPaise, previous.collectedPaise)}'
                            ' · ${metrics.bookingCount} bookings',
                        icon: Icons.payments_outlined,
                      ),
                      _Kpi(
                        label: 'Outstanding',
                        value: Money.format(metrics.outstandingPaise),
                        caption:
                            '${overdue.length} bill${overdue.length == 1 ? '' : 's'} owing',
                        icon: Icons.schedule_rounded,
                      ),
                      _Kpi(
                        label: 'Commission',
                        value: Money.format(metrics.commissionPaise),
                        caption: !setup.hasCommission
                            ? 'Rate not set'
                            : '${_delta(metrics.commissionPaise, previous.commissionPaise)}'
                                  ' · At ${(setup.commissionRateBp! / 100).toStringAsFixed(0)}%',
                        icon: Icons.percent_rounded,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.lg),
                section(DashboardSection.trend, _TrendCard(points: trend)),
                const SizedBox(height: Space.lg),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 1100;
                    final attention = section(
                      DashboardSection.attention,
                      _AttentionCard(
                        overdue: overdue,
                        complaints: openComplaints.length,
                        pending: pending,
                      ),
                    );
                    final health = section(
                      DashboardSection.health,
                      _HealthCard(sync: sync),
                    );
                    if (wide) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: attention),
                          const SizedBox(width: Space.md),
                          Expanded(child: health),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        attention,
                        const SizedBox(height: Space.md),
                        health,
                      ],
                    );
                  },
                ),
                const SizedBox(height: Space.lg),
                section(
                  DashboardSection.activity,
                  _ActivityCard(items: activity),
                ),
                const SizedBox(height: Space.lg),
                section(
                  DashboardSection.quickActions,
                  Container(
                    padding: const EdgeInsets.all(Space.md),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(Radii.lg),
                      color: scheme.surfaceContainerLow,
                      border: Border.all(color: context.palette.outlineSoft),
                    ),
                    child: Wrap(
                      spacing: Space.xs,
                      runSpacing: Space.xs,
                      children: [
                        FilledButton.icon(
                          onPressed: () => context.push('/bills/new'),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('New bill'),
                        ),
                        FilledButton.tonalIcon(
                          onPressed: () => context.push('/bills/new?kind=bulk'),
                          icon: const Icon(
                            Icons.library_add_outlined,
                            size: 18,
                          ),
                          label: const Text('New bulk bill'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/money'),
                          icon: const Icon(Icons.payments_outlined, size: 18),
                          label: const Text('Record payment'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => context.go('/bills'),
                          icon: const Icon(
                            Icons.receipt_long_outlined,
                            size: 18,
                          ),
                          label: const Text('All bills'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _delta(int current, int previous) {
    if (previous == 0) return current == 0 ? 'No change' : 'New this month';
    final change = (current - previous) / previous * 100;
    final sign = change >= 0 ? '+' : '';
    return '$sign${change.toStringAsFixed(0)}% vs last month';
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.label,
    required this.value,
    required this.caption,
    required this.icon,
    this.hero = false,
  });

  final String label;
  final String value;
  final String caption;
  final IconData icon;
  final bool hero;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.palette;
    final foreground = hero ? colors.heroForeground : scheme.onSurface;
    final muted = hero ? colors.heroMuted : scheme.onSurfaceVariant;
    return Container(
      width: 250,
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: hero ? null : scheme.surfaceContainerLow,
        gradient: hero ? colors.heroGradient : null,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: hero ? null : Border.all(color: colors.outlineSoft),
        boxShadow: hero
            ? [
                BoxShadow(
                  color: colors.glow.withValues(alpha: 0.25),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: hero
                      ? colors.heroForeground.withValues(alpha: 0.12)
                      : scheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Icon(
                  icon,
                  size: 14,
                  color: hero ? colors.heroForeground : scheme.primary,
                ),
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: foreground,
              letterSpacing: -0.3,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(color: muted),
          ),
        ],
      ),
    );
  }
}

class _TrendCard extends StatelessWidget {
  const _TrendCard({required this.points});

  final List<TrendPoint> points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final max = points.fold<int>(
      1,
      (m, p) => p.valuePaise > m ? p.valuePaise : m,
    );
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: context.palette.outlineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Booked value · last 14 days',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: Space.sm),
          SizedBox(
            height: 160,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: max.toDouble(),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: max / 3,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: scheme.outlineVariant, strokeWidth: 0.5),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: const AxisTitles(),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 18,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= points.length) {
                          return const SizedBox.shrink();
                        }
                        // Every other day keeps the labels readable.
                        if (index.isOdd) return const SizedBox.shrink();
                        return Text(
                          points[index].label,
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontSize: 9,
                            color: scheme.onSurfaceVariant,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipItem: (group, groupIndex, rod, rodIndex) =>
                        BarTooltipItem(
                          Money.format(rod.toY.round()),
                          theme.textTheme.labelSmall!.copyWith(
                            color: scheme.onSurface,
                          ),
                        ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < points.length; i++)
                    BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: points[i].valuePaise.toDouble(),
                          width: 14,
                          color: scheme.primary,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(3),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.overdue,
    required this.complaints,
    required this.pending,
  });

  final List<Bill> overdue;
  final int complaints;
  final int pending;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.palette;
    final items = <(IconData, Color, String, String)>[
      if (overdue.isNotEmpty)
        (
          Icons.error_outline_rounded,
          scheme.error,
          '${overdue.length} bills with dues',
          '${Money.format(overdue.fold<int>(0, (s, b) => s + b.duePaise))} outstanding · oldest ${Dates.date(overdue.first.bookingDate)}',
        ),
      if (complaints > 0)
        (
          Icons.support_agent_outlined,
          colors.warning,
          '$complaints open complaints',
          'Follow-ups appear in Reminders.',
        ),
      if (pending > 0)
        (
          Icons.edit_note_rounded,
          colors.info,
          '$pending amount-pending bills',
          'Set the actual amount to include them in totals.',
        ),
      if (overdue.isEmpty && complaints == 0 && pending == 0)
        (
          Icons.check_circle_outline_rounded,
          colors.success,
          'Nothing needs attention',
          'Every bill is settled and no complaint is open.',
        ),
    ];
    return _Panel(
      title: 'Needs attention',
      child: Column(
        children: [
          for (final (icon, tone, title, subtitle) in items)
            Padding(
              padding: const EdgeInsets.only(bottom: Space.xs),
              child: Row(
                children: [
                  Icon(icon, size: 18, color: tone),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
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
    );
  }
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.sync});

  final SyncUiState sync;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.palette;
    final (
      IconData icon,
      Color tone,
      String title,
      String subtitle,
    ) = switch (sync.phase) {
      SyncPhase.signedOut => (
        Icons.cloud_off_outlined,
        scheme.onSurfaceVariant,
        'Local only',
        'Cloud sync is off; everything stays on this device.',
      ),
      SyncPhase.syncing => (
        Icons.sync_rounded,
        scheme.primary,
        'Syncing…',
        'Changes are uploading.',
      ),
      SyncPhase.failed => (
        Icons.sync_problem_rounded,
        colors.warning,
        'Sync needs attention',
        sync.message ?? 'It retries automatically.',
      ),
      SyncPhase.idle =>
        sync.lastSyncAt == null
            ? (
                Icons.cloud_queue_rounded,
                scheme.onSurfaceVariant,
                'Signed in, not synced yet',
                'Run a sync from Cloud sync.',
              )
            : (
                Icons.cloud_done_outlined,
                colors.success,
                'Synced ${Dates.relative(sync.lastSyncAt!)}',
                '${sync.pendingOps} pending changes',
              ),
    };
    return _Panel(
      title: 'Health',
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: tone),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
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
              Icon(
                Icons.shield_outlined,
                size: 18,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: Space.xs),
              Expanded(
                child: Text(
                  'Offline-first · no analytics or tracking',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(color: context.palette.outlineSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              letterSpacing: -0.1,
            ),
          ),
          const SizedBox(height: Space.xs),
          child,
        ],
      ),
    );
  }
}

/// Prompt to set the branch commission rate (mobile parity): figures that
/// depend on the rate stay honest — never guessed — until it is set.
class _CommissionBanner extends StatelessWidget {
  const _CommissionBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.palette;
    return Semantics(
      container: true,
      label:
          'Set your commission rate. Commission and payable figures stay '
          'blank until the branch rate is set.',
      child: Container(
        padding: const EdgeInsets.all(Space.md),
        decoration: BoxDecoration(
          color: colors.warningSurface,
          borderRadius: BorderRadius.circular(Radii.lg),
          border: Border.all(color: colors.warning.withValues(alpha: 0.35)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: colors.warning.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(Radii.sm + 2),
              ),
              child: Icon(
                Icons.percent_rounded,
                color: colors.warning,
                size: 20,
              ),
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
                    'Reports stay honest until you tell us the branch '
                    'percentage. We will never guess it.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Space.xs),
                  TextButton.icon(
                    onPressed: () => context.push('/more/business'),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.warning,
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 36),
                    ),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                    label: const Text('Set up now'),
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

/// One merged recent event for the dashboard activity feed.
class DashboardActivityItem {
  const DashboardActivityItem({
    required this.kind,
    required this.title,
    required this.detail,
    required this.at,
  });

  final ActivityKind kind;
  final String title;
  final String detail;
  final DateTime at;
}

/// The branch's most recent events across bills, payments, complaints and
/// expenses, newest first. Pure and top-level so the merge order and limit
/// are unit-testable without pumping the dashboard.
List<DashboardActivityItem> recentDashboardActivity({
  required List<Bill> bills,
  required List<BillPayment> payments,
  required List<Complaint> complaints,
  required List<Expense> expenses,
  int limit = 8,
}) {
  final byId = {for (final bill in bills) bill.id: bill};
  final items = <DashboardActivityItem>[
    for (final bill in bills)
      DashboardActivityItem(
        kind: ActivityKind.bill,
        title: 'Bill ${bill.billNo} booked',
        detail:
            '${displayUpper(bill.toName)} · '
            '${bill.actualKnown ? Money.format(bill.actualPaise) : 'amount pending'}',
        at: bill.bookingDate,
      ),
    for (final payment in payments)
      DashboardActivityItem(
        kind: ActivityKind.payment,
        title: 'Payment received',
        detail:
            '${Money.format(payment.amountPaise)} · ${payment.method}'
            '${byId[payment.billId] == null ? '' : ' · ${byId[payment.billId]!.billNo}'}',
        at: payment.paidAt,
      ),
    for (final complaint in complaints)
      DashboardActivityItem(
        kind: ActivityKind.complaint,
        title: 'Complaint logged',
        detail:
            '${displayUpper(complaint.customerName)} · ${displayUpper(complaint.category)}',
        at: complaint.createdAt,
      ),
    for (final expense in expenses)
      DashboardActivityItem(
        kind: ActivityKind.expense,
        title: 'Expense recorded',
        detail:
            '${Money.format(expense.amountPaise)} · ${expense.category.label}',
        at: expense.spentAt,
      ),
  ]..sort((a, b) => b.at.compareTo(a.at));
  return items.take(limit).toList();
}

/// Recent-activity card: merged bills/payments/complaints/expenses feed.
class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.items});

  final List<DashboardActivityItem> items;

  IconData _icon(ActivityKind kind) => switch (kind) {
    ActivityKind.bill => Icons.receipt_long_outlined,
    ActivityKind.payment => Icons.payments_outlined,
    ActivityKind.shipment => Icons.local_shipping_outlined,
    ActivityKind.complaint => Icons.support_agent_outlined,
    ActivityKind.expense => Icons.account_balance_wallet_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.palette;
    Color tint(ActivityKind kind) => switch (kind) {
      ActivityKind.bill => scheme.primary,
      ActivityKind.payment => colors.success,
      ActivityKind.shipment => colors.info,
      ActivityKind.complaint => colors.warning,
      ActivityKind.expense => colors.danger,
    };
    return _Panel(
      title: 'Recent activity',
      child: items.isEmpty
          ? Text(
              'No recent activity yet. Bookings, payments, complaints and '
              'expenses will appear here.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            )
          : Column(
              children: [
                for (final (index, item) in items.indexed) ...[
                  if (index > 0)
                    Divider(height: 1, color: scheme.outlineVariant),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Space.xs),
                    child: Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: tint(item.kind).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(Radii.sm),
                          ),
                          child: Icon(
                            _icon(item.kind),
                            size: 17,
                            color: tint(item.kind),
                          ),
                        ),
                        const SizedBox(width: Space.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Text(
                                item.detail,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: scheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: Space.sm),
                        Text(
                          Dates.relative(item.at),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
    );
  }
}
