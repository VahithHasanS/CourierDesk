import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/command_palette/command_item.dart';
import '../../../core/command_palette/command_palette.dart';
import '../../../core/settings/theme_controller.dart';
import '../../../core/settings/theme_settings.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/date_formatters.dart';
import '../../theme/app_tokens.dart';
import 'desktop_destination.dart';
import 'desktop_rail.dart';
import 'desktop_top_bar.dart';

/// The desktop application frame: rail, top command bar and content.
///
/// It is deliberately free of router types: the caller supplies the selected
/// destination, the selection callback and the content, so the same shell
/// works with the mobile branch shell today and the desktop router later.
class DesktopShell extends ConsumerStatefulWidget {
  const DesktopShell({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    required this.location,
    required this.child,
    required this.onOpenLocation,
    this.badges = const {},
  });

  /// Destinations actually hosted by the router, in rail order.
  final List<DesktopDestination> destinations;

  /// Index into [destinations], or -1 when the location is not a destination.
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Current route path, used by the breadcrumbs.
  final String location;

  /// Pushes a non-branch route (settings pages, composers).
  final ValueChanged<String> onOpenLocation;

  final Map<String, String> badges;
  final Widget child;

  @override
  ConsumerState<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends ConsumerState<DesktopShell> {
  Future<void> _openPalette() async {
    final items = <CommandItem>[
      for (var i = 0; i < widget.destinations.length; i++)
        CommandItem(
          id: 'go-${widget.destinations[i].id}',
          label: widget.destinations[i].label,
          subtitle: 'Go to ${widget.destinations[i].label.toLowerCase()}',
          icon: widget.destinations[i].selectedIcon,
          group: CommandGroup.goTo,
          onRun: () => widget.onSelected(i),
        ),
      CommandItem(
        id: 'new-bill',
        label: 'New bill',
        subtitle: 'Book a parcel',
        icon: Icons.add_rounded,
        group: CommandGroup.actions,
        onRun: () => widget.onOpenLocation('/bills/new'),
      ),
      CommandItem(
        id: 'new-bulk-bill',
        label: 'New bulk bill',
        subtitle: 'Many documents in one booking',
        icon: Icons.library_add_outlined,
        group: CommandGroup.actions,
        onRun: () => widget.onOpenLocation('/bills/new?kind=bulk'),
      ),
      CommandItem(
        id: 'toggle-theme',
        label: 'Toggle light / dark',
        icon: Icons.contrast_rounded,
        group: CommandGroup.actions,
        onRun: () {
          final controller = ref.read(themeControllerProvider.notifier);
          final mode = ref.read(themeControllerProvider).mode;
          controller.setMode(
            mode == AppThemeMode.dark ? AppThemeMode.light : AppThemeMode.dark,
          );
        },
      ),
    ];
    await showCommandPalette(context, items: items);
  }

  /// A location that names a destination switches branch (keeping its state);
  /// anything deeper is pushed. Used by breadcrumbs and the top-bar menus, so
  /// `/settings` never pushes a second copy of the shell.
  void _openLocation(String location) {
    for (var i = 0; i < widget.destinations.length; i++) {
      if (widget.destinations[i].location == location) {
        widget.onSelected(i);
        return;
      }
    }
    widget.onOpenLocation(location);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final extended = DesktopRail.shouldExtend(width, textScale);

    return DesktopNavigationScope(
      push: _openLocation,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyK, control: true):
              _openPalette,
          const SingleActivator(LogicalKeyboardKey.keyK, meta: true):
              _openPalette,
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
            backgroundColor: scheme.surface,
            body: Row(
              children: [
                DesktopRail(
                  destinations: widget.destinations,
                  selectedIndex: widget.selectedIndex,
                  onSelected: widget.onSelected,
                  extended: extended,
                  badges: widget.badges,
                  onBrandTap: () {
                    if (widget.destinations.isNotEmpty) widget.onSelected(0);
                  },
                  syncIndicator: _RailSyncIndicator(extended: extended),
                ),
                VerticalDivider(width: 1, color: scheme.outlineVariant),
                Expanded(
                  child: Column(
                    children: [
                      DesktopTopBar(
                        location: widget.location,
                        onSearch: _openPalette,
                        onOpenLocation: _openLocation,
                        onBreadcrumbSelected: _openLocation,
                      ),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Compact sync state for the rail footer: dot + label when extended.
class _RailSyncIndicator extends ConsumerWidget {
  const _RailSyncIndicator({required this.extended});

  final bool extended;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final colors = context.palette;
    final sync = ref.watch(syncEngineProvider);

    final (Color color, String label, IconData icon) = switch (sync.phase) {
      SyncPhase.signedOut => (
        scheme.onSurfaceVariant,
        'Local only',
        Icons.cloud_off_outlined,
      ),
      SyncPhase.syncing => (scheme.primary, 'Syncing…', Icons.sync_rounded),
      SyncPhase.failed => (
        colors.warning,
        'Sync needs attention',
        Icons.sync_problem_rounded,
      ),
      SyncPhase.idle =>
        sync.lastSyncAt == null
            ? (scheme.onSurfaceVariant, 'Not synced', Icons.cloud_queue_rounded)
            : (
                colors.success,
                'Synced ${Dates.relative(sync.lastSyncAt!)}',
                Icons.cloud_done_outlined,
              ),
    };

    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: color),
        if (extended) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ],
    );

    final indicator = Semantics(
      label: 'Cloud sync: $label',
      child: InkWell(
        onTap: () => context.pushDesktop('/more/cloud-sync'),
        borderRadius: BorderRadius.circular(Radii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: content,
        ),
      ),
    );

    return extended
        ? indicator
        : Tooltip(message: 'Cloud sync · $label', child: indicator);
  }
}
