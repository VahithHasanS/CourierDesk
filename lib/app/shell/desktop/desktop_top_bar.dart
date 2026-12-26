import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/display_case.dart';
import '../../../core/notifications/in_app_scheduler.dart';
import '../../../core/settings/setup_controller.dart';
import '../../../core/settings/theme_controller.dart';
import '../../../core/settings/theme_settings.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/date_formatters.dart';
import '../../theme/app_tokens.dart';
import '../../theme/desktop_theme.dart';
import 'desktop_breadcrumbs.dart';

/// Focus ring shared by the top-bar icon buttons.
///
/// Material's default focus highlight is a faint fill; the desktop design asks
/// for a visible 2 px ring, which also survives the high-contrast palettes.
ButtonStyle desktopIconButtonStyle(BuildContext context) {
  final scheme = Theme.of(context).colorScheme;
  return IconButton.styleFrom(
    foregroundColor: scheme.onSurfaceVariant,
    hoverColor: scheme.surfaceContainerHigh,
    visualDensity: VisualDensity.compact,
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
  ).copyWith(
    side: WidgetStateProperty.resolveWith(
      (states) => states.contains(WidgetState.focused)
          ? BorderSide(color: scheme.primary, width: 2)
          : BorderSide.none,
    ),
  );
}

/// Top command bar: breadcrumbs, global search, sync, notifications, theme and
/// account.
///
/// Everything is responsive by available width: the search becomes an icon
/// before it can overflow, and the sync chip drops its label first.
class DesktopTopBar extends ConsumerWidget {
  const DesktopTopBar({
    super.key,
    required this.location,
    required this.onSearch,
    required this.onOpenLocation,
    this.onBreadcrumbSelected,
  });

  final String location;
  final VoidCallback onSearch;
  final ValueChanged<String> onOpenLocation;
  final ValueChanged<String>? onBreadcrumbSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final desktop = DesktopTheme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Color.alphaBlend(
          scheme.surfaceContainerLow.withValues(alpha: 0.92),
          scheme.surface,
        ),
        border: Border(bottom: BorderSide(color: desktop.panelBorder)),
        boxShadow: [
          BoxShadow(
            color: desktop.shadow.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: Space.md),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          // At large text scales the field's fixed height would clip, so it
          // collapses to the icon like the rail collapses to icons.
          final textScale = MediaQuery.textScalerOf(context).scale(1);
          final showSearchField =
              width >= DesktopSizes.searchFieldMinWidth && textScale <= 1.3;
          final showSyncLabel = width >= DesktopSizes.syncLabelMinWidth;

          return ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: DesktopSizes.topBarMin,
            ),
            child: Row(
              children: [
                Flexible(
                  child: DesktopBreadcrumbs(
                    crumbs: desktopCrumbsFor(location),
                    onSelected: onBreadcrumbSelected,
                  ),
                ),
                const Spacer(),
                if (showSearchField)
                  _SearchField(onTap: onSearch)
                else
                  IconButton(
                    tooltip: 'Search and commands (Ctrl+K)',
                    onPressed: onSearch,
                    style: desktopIconButtonStyle(context),
                    icon: const Icon(Icons.search_rounded, size: 20),
                  ),
                const SizedBox(width: Space.sm),
                _SyncChip(showLabel: showSyncLabel),
                const SizedBox(width: Space.xs),
                Container(width: 1, height: 22, color: desktop.panelBorder),
                const SizedBox(width: Space.xs),
                const _NotificationsButton(),
                _ThemeButton(),
                _AccountButton(onOpenLocation: onOpenLocation),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SearchField extends StatelessWidget {
  const _SearchField({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final palette = context.palette;
    return Tooltip(
      message: 'Search and commands (Ctrl+K)',
      child: Semantics(
        button: true,
        label: 'Search and commands',
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(Radii.md),
            child: Ink(
              width: DesktopSizes.searchFieldWidth,
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: Space.sm),
              decoration: BoxDecoration(
                color: Color.alphaBlend(
                  palette.sunkenSurface.withValues(alpha: 0.8),
                  scheme.surface,
                ),
                borderRadius: BorderRadius.circular(Radii.md),
                border: Border.all(color: palette.outlineSoft),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 17,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: Space.xs),
                  Expanded(
                    child: Text(
                      'Search bills, customers, actions…',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: Space.xs),
                  _ShortcutHint(label: 'Ctrl K'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShortcutHint extends StatelessWidget {
  const _ShortcutHint({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: scheme.onSurfaceVariant,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Sync state in the top bar: colour + icon + short text, never colour alone.
class _SyncChip extends ConsumerWidget {
  const _SyncChip({required this.showLabel});

  final bool showLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(syncEngineProvider);
    final colors = context.palette;
    final scheme = Theme.of(context).colorScheme;

    final (IconData icon, Color color, String label) = switch (state.phase) {
      SyncPhase.signedOut => (
        Icons.cloud_off_outlined,
        scheme.onSurfaceVariant,
        'Local only',
      ),
      SyncPhase.syncing => (Icons.sync_rounded, scheme.primary, 'Syncing…'),
      SyncPhase.failed => (
        Icons.sync_problem_rounded,
        colors.warning,
        'Sync needs attention',
      ),
      SyncPhase.idle =>
        state.lastSyncAt == null
            ? (
                Icons.cloud_queue_rounded,
                scheme.onSurfaceVariant,
                'Not synced yet',
              )
            : (
                Icons.cloud_done_outlined,
                colors.success,
                'Synced ${Dates.relative(state.lastSyncAt!)}',
              ),
    };

    return Tooltip(
      message: state.isSignedIn
          ? 'Cloud sync · $label'
          : 'Cloud sync is off. Data stays on this device.',
      child: InkWell(
        onTap: () => context.pushDesktop('/more/cloud-sync'),
        borderRadius: BorderRadius.circular(Radii.pill),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Space.xs,
            vertical: 6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationsButton extends ConsumerWidget {
  const _NotificationsButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conflicts = ref.watch(syncEngineProvider).conflicts;
    return DesktopMenuButton(
      tooltip: 'Notifications',
      icon: conflicts > 0
          ? Icons.notifications_active_outlined
          : Icons.notifications_none_rounded,
      badge: conflicts > 0 ? '$conflicts' : null,
      menu: const _NotificationsMenu(),
    );
  }
}

class _NotificationsMenu extends ConsumerWidget {
  const _NotificationsMenu();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final sync = ref.watch(syncEngineProvider);
    final planned = ref.watch(plannedRemindersProvider);

    final syncLine = switch (sync.phase) {
      SyncPhase.signedOut => 'Cloud sync is off',
      SyncPhase.syncing => 'Syncing now…',
      SyncPhase.failed => 'Last sync failed',
      SyncPhase.idle =>
        sync.lastSyncAt == null
            ? 'Signed in, not synced yet'
            : 'Last synced ${Dates.relative(sync.lastSyncAt!)}',
    };

    return SizedBox(
      width: 340,
      child: Padding(
        padding: const EdgeInsets.all(Space.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Notifications',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  'This device',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Space.xs),
            _MenuRow(
              icon: sync.phase == SyncPhase.failed
                  ? Icons.sync_problem_rounded
                  : Icons.cloud_sync_outlined,
              title: 'Cloud sync',
              subtitle: syncLine,
              tone: sync.phase == SyncPhase.failed
                  ? context.palette.warning
                  : null,
              onTap: () {
                MenuController.maybeOf(context)?.close();
                context.pushDesktop('/more/cloud-sync');
              },
            ),
            if (sync.conflicts > 0)
              _MenuRow(
                icon: Icons.merge_type_rounded,
                title:
                    '${sync.conflicts} conflict${sync.conflicts == 1 ? '' : 's'} to review',
                subtitle: 'Open cloud sync to keep one version',
                tone: context.palette.danger,
                onTap: () {
                  MenuController.maybeOf(context)?.close();
                  context.pushDesktop('/more/cloud-sync');
                },
              ),
            if (planned.isNotEmpty) ...[
              const Divider(height: Space.md),
              Text(
                'PLANNED REMINDERS',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: Space.xxs),
              for (final item in planned.take(4))
                _MenuRow(
                  icon: Icons.alarm_rounded,
                  title: item.title,
                  subtitle:
                      '${Dates.relative(item.scheduledAt)} · ${item.body}',
                  onTap: () {
                    MenuController.maybeOf(context)?.close();
                    context.pushDesktop('/more/notifications');
                  },
                ),
              if (planned.length > 4)
                Padding(
                  padding: const EdgeInsets.only(left: Space.xxl),
                  child: Text(
                    '+${planned.length - 4} more in Reminders',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
            ],
            _MenuRow(
              icon: Icons.notifications_none_rounded,
              title: 'Reminders',
              subtitle: 'Dues, follow-ups and daily summary',
              onTap: () {
                MenuController.maybeOf(context)?.close();
                context.pushDesktop('/more/notifications');
              },
            ),
            const Divider(height: Space.md),
            Text(
              'Reminders fire while CourierDesk is open on this device.',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeButton extends ConsumerWidget {
  const _ThemeButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(themeControllerProvider);
    final mode = controller.mode;
    final icon = switch (mode) {
      AppThemeMode.system => Icons.brightness_auto_rounded,
      AppThemeMode.light => Icons.light_mode_rounded,
      AppThemeMode.dark => Icons.dark_mode_rounded,
    };
    return DesktopMenuButton(
      tooltip: 'Theme',
      icon: icon,
      menuChildrenBuilder: (context, ref) => [
        for (final option in AppThemeMode.values)
          MenuItemButton(
            leadingIcon: Icon(switch (option) {
              AppThemeMode.system => Icons.brightness_auto_rounded,
              AppThemeMode.light => Icons.light_mode_rounded,
              AppThemeMode.dark => Icons.dark_mode_rounded,
            }, size: 18),
            trailingIcon: option == mode
                ? const Icon(Icons.check_rounded, size: 18)
                : null,
            onPressed: () =>
                ref.read(themeControllerProvider.notifier).setMode(option),
            child: Text(switch (option) {
              AppThemeMode.system => 'Match system',
              AppThemeMode.light => 'Light',
              AppThemeMode.dark => 'Dark',
            }),
          ),
      ],
    );
  }
}

class _AccountButton extends ConsumerWidget {
  const _AccountButton({required this.onOpenLocation});

  final ValueChanged<String> onOpenLocation;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final setup = ref.watch(setupControllerProvider);
    final sync = ref.watch(syncEngineProvider);
    final scheme = Theme.of(context).colorScheme;

    final initials = setup.businessName
        .split(' ')
        .where((word) => word.isNotEmpty)
        .take(2)
        .map((word) => word.characters.first.toUpperCase())
        .join();

    return DesktopMenuButton(
      tooltip: 'Account',
      icon: null,
      customIcon: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primary.withValues(alpha: 0.16),
              scheme.primary.withValues(alpha: 0.06),
            ],
          ),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.22)),
        ),
        child: Text(
          initials.isEmpty ? 'CD' : initials,
          style: TextStyle(
            color: scheme.primary,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.2,
          ),
        ),
      ),
      menuChildrenBuilder: (context, ref) => [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.sm,
            Space.sm,
            Space.sm,
            Space.xs,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                displayUpper(setup.businessName),
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                sync.email ?? 'Branch PC-4 · Namakkal',
                style: Theme.of(context).textTheme.labelSmall
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        for (final (icon, label, location) in [
          (Icons.storefront_outlined, 'Business profile', '/more/business'),
          (Icons.cloud_sync_outlined, 'Cloud sync', '/more/cloud-sync'),
          (Icons.settings_outlined, 'Settings', '/settings'),
          (Icons.info_outline_rounded, 'About CourierDesk', '/more/about'),
        ])
          MenuItemButton(
            leadingIcon: Icon(icon, size: 18),
            onPressed: () => onOpenLocation(location),
            child: Text(label),
          ),
      ],
    );
  }
}

/// Icon button that opens a menu. Keeps focus, Esc handling and anchoring
/// consistent for the bell, theme and account menus.
class DesktopMenuButton extends StatelessWidget {
  const DesktopMenuButton({
    super.key,
    required this.tooltip,
    this.icon,
    this.customIcon,
    this.badge,
    this.menu,
    this.menuChildrenBuilder,
  });

  final String tooltip;
  final IconData? icon;
  final Widget? customIcon;
  final String? badge;
  final Widget? menu;
  final List<Widget> Function(BuildContext context, WidgetRef ref)?
  menuChildrenBuilder;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget button(BuildContext context, MenuController controller) {
      final content = customIcon ?? Icon(icon, size: 20);
      return IconButton(
        tooltip: tooltip,
        onPressed: () =>
            controller.isOpen ? controller.close() : controller.open(),
        style: desktopIconButtonStyle(context),
        icon: badge == null
            ? content
            : Badge(
                label: Text(badge!),
                backgroundColor: scheme.error,
                textColor: scheme.onError,
                child: content,
              ),
      );
    }

    final menuStyle = MenuStyle(
      backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
      surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
      elevation: const WidgetStatePropertyAll(10),
      shadowColor: WidgetStatePropertyAll(Colors.black.withValues(alpha: 0.18)),
      padding: const WidgetStatePropertyAll(EdgeInsets.zero),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
    );

    if (menuChildrenBuilder != null) {
      return Consumer(
        builder: (context, ref, _) => MenuAnchor(
          style: menuStyle,
          menuChildren: menuChildrenBuilder!(context, ref),
          builder: (context, controller, _) => button(context, controller),
        ),
      );
    }
    return MenuAnchor(
      style: menuStyle,
      menuChildren: [menu ?? const SizedBox.shrink()],
      builder: (context, controller, _) => button(context, controller),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.tone,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Color? tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = tone ?? scheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Space.xs,
          vertical: Space.xs,
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
    );
  }
}

/// Small helper so the top bar can navigate without importing go_router in
/// every widget (and so tests can run it without a router).
extension DesktopNavigation on BuildContext {
  void pushDesktop(String location) {
    final router = DesktopNavigationScope.maybeOf(this);
    if (router != null) {
      router(location);
      return;
    }
    // No router in scope (e.g. a component test): nothing to navigate.
  }
}

/// Provides the push callback to the shell's descendants.
class DesktopNavigationScope extends InheritedWidget {
  const DesktopNavigationScope({
    super.key,
    required this.push,
    required super.child,
  });

  final ValueChanged<String> push;

  static ValueChanged<String>? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<DesktopNavigationScope>()
      ?.push;

  @override
  bool updateShouldNotify(DesktopNavigationScope oldWidget) =>
      push != oldWidget.push;
}
