import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/utils/haptics.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/metric_tile.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/status_pill.dart';

/// Backup, restore and import live here. Phase 0 is honest scaffolding: the
/// layout, the wording and the privacy promises are final, the engine is not.
class DataScreen extends ConsumerWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = context.palette;
    final bills = ref.watch(billsProvider);
    final customers = ref.watch(customersProvider);
    final expenses = ref.watch(expensesProvider);
    final complaints = ref.watch(complaintsProvider);
    final horizontal = MediaQuery.sizeOf(context).width >= 900
        ? Space.xxl
        : Space.md;

    return Scaffold(
      appBar: AppBar(title: const Text('Backup and import')),
      body: SafeArea(
        top: false,
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(horizontal, Space.md, horizontal, 80),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(
                      title: 'On this device',
                      subtitle: 'A quick look at what CourierDesk holds',
                    ),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final columns = constraints.maxWidth >= 620 ? 4 : 2;
                        const gap = Space.xs;
                        final width =
                            (constraints.maxWidth - gap * (columns - 1)) /
                            columns;
                        final tiles = [
                          MetricTile(
                            label: 'Bills',
                            icon: Icons.receipt_long_outlined,
                            value: Text('${bills.length}'),
                            caption: 'Booking records',
                          ),
                          MetricTile(
                            label: 'Customers',
                            icon: Icons.people_outline_rounded,
                            value: Text('${customers.length}'),
                            caption: 'Branch contacts',
                          ),
                          MetricTile(
                            label: 'Expenses',
                            icon: Icons.receipt_outlined,
                            value: Text('${expenses.length}'),
                            tone: colors.danger,
                            caption: 'Cash book entries',
                          ),
                          MetricTile(
                            label: 'Complaints',
                            icon: Icons.support_agent_outlined,
                            value: Text('${complaints.length}'),
                            tone: colors.warning,
                            caption: 'All time',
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
                      title: 'Backup',
                      subtitle: 'One encrypted file, saved where you choose',
                    ),
                    AppCard(
                      padding: EdgeInsets.zero,
                      clip: true,
                      child: Column(
                        children: [
                          _ActionRow(
                            icon: Icons.save_alt_rounded,
                            title: 'Export encrypted backup',
                            subtitle:
                                'Everything — bills, customers, payments, '
                                'expenses, complaints — in one file.',
                            badge: 'Phase 3',
                            onTap: () => _notYet(context, 'Encrypted backup'),
                          ),
                          const Divider(height: 1),
                          _ActionRow(
                            icon: Icons.restore_rounded,
                            title: 'Restore from backup',
                            subtitle:
                                'Choose a CourierDesk backup file. Existing '
                                'records are never silently overwritten.',
                            badge: 'Phase 3',
                            onTap: () => _notYet(context, 'Restore'),
                          ),
                          const Divider(height: 1),
                          _ActionRow(
                            icon: Icons.upload_file_outlined,
                            title: 'Import CSV',
                            subtitle:
                                'Bring old bills or customers in from a '
                                'spreadsheet, with a preview before saving.',
                            badge: 'Phase 3',
                            onTap: () => _notYet(context, 'CSV import'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Privacy',
                      subtitle: 'Where your data lives',
                    ),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const StatusPill(
                            label: 'Local only',
                            tone: PillTone.success,
                            dense: true,
                            icon: Icons.lock_outline_rounded,
                          ),
                          const SizedBox(height: Space.sm),
                          Text(
                            'CourierDesk stores everything in a SQLite database '
                            'inside this app. There is no account, no cloud '
                            'sync, no analytics and no tracking. Uninstalling '
                            'the app deletes the data, which is why backups '
                            'matter.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.md),
                          Container(
                            padding: const EdgeInsets.all(Space.sm),
                            decoration: BoxDecoration(
                              color: colors.warningSurface,
                              borderRadius: BorderRadius.circular(Radii.md),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.info_outline_rounded,
                                  size: 16,
                                  color: colors.warning,
                                ),
                                const SizedBox(width: Space.xs),
                                Expanded(
                                  child: Text(
                                    'Demo data is not real business data. It is '
                                    'replaced by your own records when the '
                                    'database arrives in Phase 1.',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Space.xl),
                    SectionHeader(
                      title: 'Danger zone',
                      subtitle: 'Deliberately hard to reach',
                    ),
                    AppCard(
                      borderColor: colors.danger.withValues(alpha: 0.25),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Reset all data',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: Space.xxs),
                          Text(
                            'Deletes every record on this device. Requires a '
                            'typed confirmation and a fresh backup in Phase 3.',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: Space.sm),
                          OutlinedButton.icon(
                            onPressed: () => _notYet(context, 'Data reset'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: colors.danger,
                              side: BorderSide(
                                color: colors.danger.withValues(alpha: 0.4),
                              ),
                              minimumSize: const Size(0, 48),
                            ),
                            icon: const Icon(
                              Icons.delete_outline_rounded,
                              size: 18,
                            ),
                            label: const Text('Reset all data'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _notYet(BuildContext context, String feature) {
    Haptics.tap();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '$feature arrives with the database in Phase 1–3. '
          'Nothing was changed.',
        ),
      ),
    );
  }
}

class _ActionRow extends StatelessWidget {
  const _ActionRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.md,
          vertical: Space.sm + 2,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(Radii.md),
              ),
              child: Icon(icon, size: 20, color: theme.colorScheme.primary),
            ),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Space.xs,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(title, style: theme.textTheme.titleSmall),
                      if (badge != null)
                        StatusPill(
                          label: badge!,
                          tone: PillTone.neutral,
                          dense: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: 1),
                  Text(
                    subtitle,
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
