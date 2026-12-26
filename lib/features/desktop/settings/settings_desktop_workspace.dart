import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../app/theme/app_tokens.dart';
import '../../../core/widgets/desktop/ledger_page.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/platform/app_platform.dart';
import '../../../core/platform/platform_providers.dart';
import '../../../core/providers/app_providers.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/date_formatters.dart';
import '../../settings/presentation/about_screen.dart';
import '../../settings/presentation/appearance_screen.dart';
import '../../settings/presentation/business_screen.dart';
import '../../settings/presentation/cloud_sync_screen.dart';
import '../../settings/presentation/data_screen.dart';
import '../../settings/presentation/notifications_screen.dart';
import '../../../core/security/app_lock.dart';
import '../../settings/presentation/users_screen.dart';
import 'auto_backup_page.dart';
import 'sync_activity_page.dart';

/// Categories of the desktop settings shell.
enum SettingsCategory {
  appearance('Appearance', Icons.palette_outlined),
  business('Business profile', Icons.storefront_outlined),
  sync('Cloud sync', Icons.cloud_sync_outlined),
  syncActivity('Sync activity', Icons.sync_rounded),
  users('Users & access', Icons.group_outlined),
  data('Backup & import', Icons.backup_outlined),
  autoBackup('Auto-backup', Icons.save_outlined),
  reminders('Reminders', Icons.notifications_none_rounded),
  window('Window & layout', Icons.desktop_windows_outlined),
  appLock('App lock', Icons.lock_outline_rounded),
  diagnostics('Diagnostics', Icons.monitor_heart_outlined),
  about('About', Icons.info_outline_rounded);

  const SettingsCategory(this.label, this.icon);

  final String label;
  final IconData icon;

  /// Categories the rail shows. Users & access is admin-only (Phase 4):
  /// staff never see the entry, and the screen itself re-checks.
  static List<SettingsCategory> visibleFor({required bool isAdmin}) => [
    for (final category in SettingsCategory.values)
      if (category != SettingsCategory.users || isAdmin) category,
  ];
}

/// Desktop settings shell: categories on the left, the page on the right.
///
/// Existing settings screens are hosted unchanged (so every setting stays
/// reachable and identical to mobile); the two desktop-only pages add window
/// and layout reset, the data folder, and copyable diagnostics.
class SettingsDesktopWorkspace extends ConsumerStatefulWidget {
  const SettingsDesktopWorkspace({super.key});

  @override
  ConsumerState<SettingsDesktopWorkspace> createState() =>
      _SettingsDesktopWorkspaceState();
}

class _SettingsDesktopWorkspaceState
    extends ConsumerState<SettingsDesktopWorkspace> {
  SettingsCategory _category = SettingsCategory.appearance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 248,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            border: Border(
              right: BorderSide(color: context.palette.outlineSoft),
            ),
          ),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              Space.xs,
              Space.lg,
              Space.xs,
              Space.md,
            ),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.sm,
                  0,
                  Space.sm,
                  Space.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WORKSPACE',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Settings',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.6,
                      ),
                    ),
                  ],
                ),
              ),
              for (final category in SettingsCategory.visibleFor(
                isAdmin: ref.watch(syncEngineProvider).isAdmin,
              ))
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Material(
                    color: category == _category
                        ? scheme.primaryContainer.withValues(alpha: 0.55)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(Radii.md),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(Radii.md),
                      hoverColor: scheme.surfaceContainerHigh.withValues(
                        alpha: 0.6,
                      ),
                      onTap: () => setState(() => _category = category),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: Space.sm,
                          vertical: 9,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              category.icon,
                              size: 18,
                              color: category == _category
                                  ? scheme.primary
                                  : scheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: Space.sm),
                            Expanded(
                              child: Text(
                                category.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: category == _category
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: category == _category
                                      ? scheme.onPrimaryContainer
                                      : scheme.onSurface,
                                ),
                              ),
                            ),
                            if (category == _category)
                              Container(
                                width: 3,
                                height: 14,
                                decoration: BoxDecoration(
                                  color: scheme.primary,
                                  borderRadius: BorderRadius.circular(2),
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
        ),
        VerticalDivider(width: 1, color: scheme.outlineVariant),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(Space.lg),
            child: LedgerSheet(
              padding: EdgeInsets.zero,
              child: switch (_category) {
                SettingsCategory.appearance => const AppearanceScreen(),
                SettingsCategory.business => const BusinessProfileScreen(),
                SettingsCategory.sync => const CloudSyncScreen(),
                SettingsCategory.syncActivity => const SyncActivityPage(),
                SettingsCategory.users => const UsersScreen(),
                SettingsCategory.data => const DataScreen(),
                SettingsCategory.autoBackup => const AutoBackupPage(),
                SettingsCategory.reminders => const NotificationsScreen(),
                SettingsCategory.window => const WindowLayoutPage(),
                SettingsCategory.appLock => const AppLockPage(),
                SettingsCategory.diagnostics => const DiagnosticsPage(),
                SettingsCategory.about => const AboutScreen(),
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// The app documents folder, or a placeholder when the platform has none
/// (tests, web).
Future<String> documentsFolderPath() async {
  try {
    return (await getApplicationDocumentsDirectory()).path;
  } on Object {
    return 'unavailable';
  }
}

/// Window geometry, layout memories and the data folder.
class WindowLayoutPage extends ConsumerWidget {
  const WindowLayoutPage({super.key});

  Future<void> _resetLayout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset layout?'),
        content: const Text(
          'Pane widths, grid columns, saved views, dashboard sections and '
          'window geometry return to their defaults. Bills, customers and '
          'money are not touched.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final prefs = ref.read(appPreferencesProvider);
    await ref.read(uiPreferencesProvider).clearAll();
    await prefs.clearWindowBounds();
    await ref.read(windowServiceProvider).reset();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text('Layout reset.')));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final bounds = ref.read(appPreferencesProvider).loadWindowBounds();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.md),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Window & layout', style: theme.textTheme.titleLarge),
              const SizedBox(height: Space.xs),
              Text(
                'The desktop remembers how you left it.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              _SettingCard(
                title: 'Window',
                subtitle: bounds == null
                    ? 'Default size (1280 × 800), centred'
                    : '${bounds.width.round()} × ${bounds.height.round()}'
                          '${bounds.hasPosition ? ' at ${bounds.left!.round()}, ${bounds.top!.round()}' : ''}'
                          '${bounds.maximised ? ' · maximised' : ''}',
                action: OutlinedButton(
                  onPressed: () async {
                    await ref.read(appPreferencesProvider).clearWindowBounds();
                    await ref.read(windowServiceProvider).reset();
                  },
                  child: const Text('Reset window'),
                ),
              ),
              const SizedBox(height: Space.sm),
              _SettingCard(
                title: 'Layout',
                subtitle: 'Pane widths, grid columns, saved views and dashboard sections',
                action: OutlinedButton(
                  onPressed: () => _resetLayout(context, ref),
                  child: const Text('Reset layout'),
                ),
              ),
              const SizedBox(height: Space.sm),
              _SettingCard(
                title: 'Data folder',
                subtitle: 'Where backups and exports are written',
                action: OutlinedButton(
                  onPressed: () async {
                    final path = await documentsFolderPath();
                    final ok = await ref
                        .read(fileSaveServiceProvider)
                        .revealInFolder(path);
                    if (!context.mounted || ok) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Data folder: $path')),
                    );
                  },
                  child: const Text('Open data folder'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Support information that can be copied and pasted into a report.
class DiagnosticsPage extends ConsumerWidget {
  const DiagnosticsPage({super.key});

  Future<String> _diagnostics(WidgetRef ref) async {
    final platform = AppPlatform.current;
    final sync = ref.read(syncEngineProvider);
    final prefs = ref.read(appPreferencesProvider);
    final docs = await documentsFolderPath();
    final bounds = prefs.loadWindowBounds();
    return [
      'CourierDesk diagnostics',
      'Platform: ${platform.label} (desktop: ${platform.isDesktop})',
      'Documents folder: $docs',
      'Window: ${bounds?.toString() ?? 'default'}',
      'Text scale: ${prefs.loadThemeSettings().textScale}',
      '',
      'Bills: ${ref.read(billsProvider).length}',
      'Customers: ${ref.read(customersProvider).length}',
      'Payments: ${ref.read(paymentsProvider).length}',
      'Expenses: ${ref.read(expensesProvider).length}',
      'Complaints: ${ref.read(complaintsProvider).length}',
      'Bulk documents: ${ref.read(bulkDocumentsProvider).length}',
      '',
      'Sync: ${sync.phase.name}'
          '${sync.email == null ? ' (signed out)' : ' (${sync.email})'}',
      'Pending ops: ${sync.pendingOps}',
      'Conflicts: ${sync.conflicts}',
      'Last sync: ${sync.lastSyncAt == null ? 'never' : Dates.dateTime(sync.lastSyncAt!)}',
    ].join('\n');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return FutureBuilder<String>(
      future: _diagnostics(ref),
      builder: (context, snapshot) {
        final text = snapshot.data ?? 'Collecting…';
        return SingleChildScrollView(
          padding: const EdgeInsets.all(Space.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Diagnostics',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                      FilledButton.tonalIcon(
                        onPressed: snapshot.hasData
                            ? () {
                                // Fire-and-forget: the platform clipboard
                                // reply must not delay the confirmation.
                                unawaited(
                                  Clipboard.setData(
                                    ClipboardData(text: snapshot.data!),
                                  ),
                                );
                                ScaffoldMessenger.of(context)
                                  ..hideCurrentSnackBar()
                                  ..showSnackBar(
                                    const SnackBar(
                                      content: Text('Diagnostics copied.'),
                                    ),
                                  );
                              }
                            : null,
                        icon: const Icon(Icons.copy_rounded, size: 16),
                        label: const Text('Copy'),
                      ),
                    ],
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    'Support information only: no customer names, phone '
                    'numbers or amounts.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  Container(
                    padding: const EdgeInsets.all(Space.sm),
                    decoration: BoxDecoration(
                      color: context.palette.sunkenSurface,
                      borderRadius: BorderRadius.circular(Radii.md),
                      border: Border.all(color: scheme.outlineVariant),
                    ),
                    child: SelectableText(
                      text,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFamily: 'monospace',
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SettingCard extends StatelessWidget {
  const _SettingCard({
    required this.title,
    required this.subtitle,
    required this.action,
  });

  final String title;
  final String subtitle;
  final Widget action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(Radii.md),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: Space.sm),
          action,
        ],
      ),
    );
  }
}
