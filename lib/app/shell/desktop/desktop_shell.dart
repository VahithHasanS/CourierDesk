import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:printing/printing.dart';

import '../../../core/command_palette/command_palette.dart';
import '../../../core/command_palette/index.dart';
import '../../../core/demo/demo_providers.dart';
import '../../../core/demo/models.dart';
import '../../../core/sync/sync_engine.dart';
import '../../../core/utils/date_formatters.dart';
import '../../../features/bills/presentation/bill_detail_screen.dart';
import '../../theme/app_tokens.dart';
import '../../theme/desktop_theme.dart';
import 'desktop_destination.dart';
import 'desktop_rail.dart';
import 'desktop_top_bar.dart';
import 'shortcut_help_sheet.dart';
import 'shortcuts.dart';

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
    final index = ref.read(commandIndexProvider);
    final items = [
      for (final item in index.build(
        onOpenLocation: _openLocation,
        onSelectDestination: widget.onSelected,
      ))
        // Running a command also records it for the Recent group.
        withRecent(index, item),
    ];
    await showCommandPalette(context, items: items);
  }

  /// The action table for every registered shortcut.
  ///
  /// Delete is disabled while a text field has focus so backspace/delete keep
  /// editing text; the other bindings all carry modifiers the text field does
  /// not use.
  Map<Type, Action<Intent>> _actions(BuildContext context) {
    return <Type, Action<Intent>>{
      OpenPaletteIntent: CallbackAction<OpenPaletteIntent>(
        onInvoke: (_) {
          _openPalette();
          return null;
        },
      ),
      OpenShortcutHelpIntent: CallbackAction<OpenShortcutHelpIntent>(
        onInvoke: (_) {
          showShortcutHelp(context);
          return null;
        },
      ),
      GoToDestinationIntent: CallbackAction<GoToDestinationIntent>(
        onInvoke: (intent) {
          if (intent.index < widget.destinations.length) {
            widget.onSelected(intent.index);
          }
          return null;
        },
      ),
      NewBillIntent: CallbackAction<NewBillIntent>(
        onInvoke: (intent) {
          _openLocation(intent.bulk ? '/bills/new?kind=bulk' : '/bills/new');
          return null;
        },
      ),
      SyncNowIntent: CallbackAction<SyncNowIntent>(
        onInvoke: (_) {
          _syncNow(context);
          return null;
        },
      ),
      PrintSelectedBillIntent: CallbackAction<PrintSelectedBillIntent>(
        onInvoke: (_) {
          _printSelectedBill(context);
          return null;
        },
      ),
      EditSelectedBillIntent: CallbackAction<EditSelectedBillIntent>(
        onInvoke: (_) {
          _editSelectedBill(context);
          return null;
        },
      ),
      DeleteSelectedBillIntent: _DeleteBillAction(
        onInvoke: (context) => _deleteSelectedBill(context),
      ),
    };
  }

  Bill? _selectedBill() {
    final id = ref.read(selectedBillIdProvider);
    if (id == null) return null;
    for (final bill in ref.read(billsProvider)) {
      if (bill.id == id) return bill;
    }
    return null;
  }

  void _snack(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _syncNow(BuildContext context) async {
    final state = await ref.read(syncEngineProvider.notifier).syncNow();
    if (!context.mounted) return;
    _snack(context, switch (state.phase) {
      SyncPhase.signedOut => 'Sign in to sync in Settings → Cloud sync.',
      SyncPhase.failed => 'Sync failed. It will retry automatically.',
      SyncPhase.syncing => 'Sync already running…',
      SyncPhase.idle =>
        state.lastSyncAt == null
            ? 'Sync finished.'
            : 'Synced ${Dates.relative(state.lastSyncAt!)}.',
    });
  }

  Future<void> _printSelectedBill(BuildContext context) async {
    final bill = _selectedBill();
    if (bill == null) {
      _snack(context, 'Select a bill to print.');
      return;
    }
    try {
      await Printing.layoutPdf(onLayout: (_) => buildBillPdf(ref, bill));
    } on Object {
      if (context.mounted) _snack(context, 'Could not open printing.');
    }
  }

  void _editSelectedBill(BuildContext context) {
    final bill = _selectedBill();
    if (bill == null) {
      _snack(context, 'Select a bill to edit.');
      return;
    }
    openBillEditor(context, bill);
  }

  Future<void> _deleteSelectedBill(BuildContext context) async {
    final bill = _selectedBill();
    if (bill == null) {
      _snack(context, 'Select a bill to delete.');
      return;
    }
    await confirmDeleteBill(context, ref, bill, popOnSuccess: false);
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
      child: Shortcuts(
        shortcuts: desktopShortcutBindings(),
        child: Actions(
          actions: _actions(context),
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
                  Expanded(
                    child: Column(
                      children: [
                        DesktopTopBar(
                          location: widget.location,
                          onSearch: _openPalette,
                          onOpenLocation: _openLocation,
                          onBreadcrumbSelected: _openLocation,
                        ),
                        Expanded(
                          child: ColoredBox(
                            color: scheme.surface,
                            child: widget.child,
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
    );
  }
}

/// Delete-only action: disabled while a text field has focus so the key keeps
/// deleting characters there.
class _DeleteBillAction extends Action<DeleteSelectedBillIntent> {
  _DeleteBillAction({required this.onInvoke});

  final void Function(BuildContext context) onInvoke;

  @override
  bool isEnabled(DeleteSelectedBillIntent intent) {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return true;
    return focusContext.widget is! EditableText &&
        focusContext.findAncestorWidgetOfExactType<EditableText>() == null;
  }

  @override
  Object? invoke(DeleteSelectedBillIntent intent) {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext != null) onInvoke(focusContext);
    return null;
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

    final rail = DesktopTheme.of(context);
    // State colours are tuned for light surfaces; lighten them onto the
    // dark rail so icons stay readable in every palette.
    Color onRail(Color c) => Color.lerp(c, Colors.white, 0.45)!;
    final railColor = color == scheme.onSurfaceVariant
        ? rail.railMuted
        : onRail(color);
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: railColor),
        if (extended) ...[
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: rail.railForeground,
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
