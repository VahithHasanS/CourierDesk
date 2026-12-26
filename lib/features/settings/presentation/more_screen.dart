import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/shell/brand_mark.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../core/utils/display_case.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/utils/money.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';
import '../../../core/sync/sync_engine.dart';

String _cloudSubtitle(WidgetRef ref) {
  final state = ref.watch(syncEngineProvider);
  return switch (state.phase) {
    SyncPhase.signedOut => 'Connect your server (optional)',
    SyncPhase.syncing => 'Syncing…',
    SyncPhase.failed => 'Sync needs attention — tap to retry',
    SyncPhase.idle =>
      state.lastSyncAt == null
          ? 'Signed in · not synced yet'
          : 'Synced ${Dates.relative(state.lastSyncAt!)}',
  };
}

/// Desktop: forget the remembered geometry and centre the window again.
Future<void> _resetWindowLayout(BuildContext context, WidgetRef ref) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Reset window layout?'),
      content: const Text(
        'The window returns to its default size, centred on this screen. '
        'The remembered size and position are forgotten.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Keep'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Reset'),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return;

  final service = ref.read(windowServiceProvider);
  final prefs = ref.read(appPreferencesProvider);
  await prefs.clearWindowBounds();
  await service.reset();
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Window layout reset to the default.')),
  );
}

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final setup = ref.watch(setupControllerProvider);
    final openComplaints = ref.watch(openComplaintsProvider);
    final bills = ref.watch(billsProvider);
    final dueBills = bills.where((bill) => bill.duePaise > 0).length;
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
                  constraints: const BoxConstraints(maxWidth: 760),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'More',
                        style: theme.textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.8,
                        ),
                      ),
                      Text(
                        'Business, look and data',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: Space.md),
                      AppCard(
                        onTap: () => context.push('/more/business'),
                        child: Row(
                          children: [
                            const BrandMark(size: 46, showGlow: true),
                            const SizedBox(width: Space.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    displayUpper(setup.businessName),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 2),
                                  Wrap(
                                    spacing: Space.xxs,
                                    runSpacing: Space.xxs,
                                    children: [
                                      const StatusPill(
                                        label: 'PC-4 · Namakkal',
                                        tone: PillTone.brand,
                                        dense: true,
                                        icon: Icons.place_outlined,
                                      ),
                                      if (setup.hasCommission)
                                        StatusPill(
                                          label:
                                              '${Money.basisPointsToPercent(setup.commissionRateBp!).toStringAsFixed(setup.commissionRateBp! % 100 == 0 ? 0 : 2)}% commission',
                                          tone: PillTone.success,
                                          dense: true,
                                          icon: Icons.percent_rounded,
                                        )
                                      else
                                        const StatusPill(
                                          label: 'Commission not set',
                                          tone: PillTone.warning,
                                          dense: true,
                                          icon: Icons.percent_rounded,
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: Space.xs),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.xl),
                      SectionHeader(
                        title: 'Operations',
                        subtitle: 'The working parts of the branch',
                      ),
                      AppCard(
                        padding: EdgeInsets.zero,
                        clip: true,
                        child: Column(
                          children: [
                            _MoreTile(
                              icon: Icons.receipt_long_outlined,
                              title: 'Bills and shipments',
                              subtitle:
                                  '${bills.length} bills · $dueBills with dues',
                              onTap: () => context.go('/bills'),
                            ),
                            const Divider(height: 1),
                            _MoreTile(
                              icon: Icons.insights_outlined,
                              title: 'Reports',
                              subtitle: 'Revenue, commission, dues and trends',
                              onTap: () => context.push('/more/reports'),
                            ),
                            const Divider(height: 1),
                            _MoreTile(
                              icon: Icons.support_agent_outlined,
                              title: 'Complaints',
                              subtitle: openComplaints.isEmpty
                                  ? 'Nothing open'
                                  : '${openComplaints.length} open · '
                                        '${openComplaints.where((c) => c.priority.name == 'high').length} high priority',
                              badge: openComplaints.isEmpty
                                  ? null
                                  : '${openComplaints.length}',
                              tone: colors.warning,
                              onTap: () => context.push('/more/complaints'),
                            ),
                            const Divider(height: 1),
                            _MoreTile(
                              icon: Icons.account_balance_wallet_outlined,
                              title: 'Money and expenses',
                              subtitle: 'Dues, payments and cash book',
                              onTap: () => context.go('/money'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.xl),
                      SectionHeader(
                        title: 'Personalise',
                        subtitle: 'You will look at this every day',
                      ),
                      AppCard(
                        padding: EdgeInsets.zero,
                        clip: true,
                        child: Column(
                          children: [
                            _MoreTile(
                              icon: Icons.palette_outlined,
                              title: 'Appearance',
                              subtitle:
                                  'Theme, palette, AMOLED, text size, motion',
                              onTap: () => context.push('/more/appearance'),
                            ),
                            // Desktop only: the window is remembered, so the
                            // user needs a way back to the default layout.
                            if (ref.watch(appPlatformProvider).isDesktop) ...[
                              const Divider(height: 1),
                              _MoreTile(
                                icon: Icons.desktop_windows_outlined,
                                title: 'Window and layout',
                                subtitle:
                                    'Reset size and position to the default',
                                onTap: () => _resetWindowLayout(context, ref),
                              ),
                            ],
                            const Divider(height: 1),
                            _MoreTile(
                              icon: Icons.storefront_outlined,
                              title: 'Business profile',
                              subtitle:
                                  'Name, commission rate and bill defaults',
                              onTap: () => context.push('/more/business'),
                            ),
                            const Divider(height: 1),
                            _MoreTile(
                              icon: Icons.notifications_none_rounded,
                              title: 'Reminders',
                              subtitle: 'Dues, follow-ups and daily summary',
                              onTap: () => context.push('/more/notifications'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.xl),
                      SectionHeader(title: 'Data and support'),
                      AppCard(
                        padding: EdgeInsets.zero,
                        clip: true,
                        child: Column(
                          children: [
                            _MoreTile(
                              icon: Icons.cloud_sync_outlined,
                              title: 'Cloud sync',
                              subtitle: _cloudSubtitle(ref),
                              onTap: () => context.push('/more/cloud-sync'),
                            ),
                            const Divider(height: 1),
                            _MoreTile(
                              icon: Icons.backup_outlined,
                              title: 'Backup and import',
                              subtitle: 'Backup file, restore and CSV import',
                              onTap: () => context.push('/more/data'),
                            ),
                            const Divider(height: 1),
                            _MoreTile(
                              icon: Icons.info_outline_rounded,
                              title: 'About CourierDesk',
                              subtitle: 'Version, privacy and credits',
                              onTap: () => context.push('/more/about'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: Space.xl),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.lock_outline_rounded,
                            size: 14,
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 5),
                          Flexible(
                            child: Text(
                              'Offline-first. Syncs only to your own server. No analytics, no tracking.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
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
      ),
    );
  }
}

class _MoreTile extends StatelessWidget {
  const _MoreTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.tone,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = tone ?? theme.colorScheme.primary;
    return InkWell(
      onTap: () {
        Haptics.tap();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm + 2,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(Radii.md),
              ),
              child: Icon(icon, size: 20, color: accent),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      if (badge != null) ...[
                        const SizedBox(width: Space.xs),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: accent,
                            borderRadius: BorderRadius.circular(Radii.pill),
                          ),
                          child: Text(
                            badge!,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Space.xxs),
            Icon(
              Icons.chevron_right_rounded,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

/// Small helper reused by Settings screens for a labelled value row.
class SettingRow extends StatelessWidget {
  const SettingRow({
    super.key,
    required this.label,
    this.value,
    this.valueWidget,
    this.icon,
    this.onTap,
  });

  final String label;
  final String? value;
  final Widget? valueWidget;
  final IconData? icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: Space.md,
        vertical: Space.sm + 2,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
            const SizedBox(width: Space.sm),
          ],
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          const SizedBox(width: Space.xs),
          if (valueWidget != null)
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: valueWidget,
              ),
            )
          else if (value != null)
            Flexible(
              child: Text(
                value!,
                textAlign: TextAlign.right,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          if (onTap != null) ...[
            const SizedBox(width: 2),
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
    if (onTap == null) return row;
    return InkWell(onTap: onTap, child: row);
  }
}
