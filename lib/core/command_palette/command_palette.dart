import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_tokens.dart';
import 'command_item.dart';
import 'matcher.dart';

/// Opens the command palette over the current page.
///
/// 640 px wide, top-aligned at ~12 % of the viewport height, fade + 0.98→1
/// scale, and always dismissible with Esc or a barrier tap.
Future<void> showCommandPalette(
  BuildContext context, {
  required List<CommandItem> items,
  String hintText = 'Search bills, customers, or type a command…',
}) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close command palette',
    barrierColor: Colors.black.withValues(alpha: 0.45),
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180),
    pageBuilder: (context, animation, secondaryAnimation) {
      return Align(
        alignment: const Alignment(0, -0.76),
        child: Padding(
          padding: const EdgeInsets.all(Space.md),
          child: CommandPalette(items: items, hintText: hintText),
        ),
      );
    },
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          alignment: Alignment.topCenter,
          scale: Tween<double>(begin: 0.98, end: 1).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// The palette surface: search field, grouped results, footer.
class CommandPalette extends StatefulWidget {
  const CommandPalette({
    super.key,
    required this.items,
    this.hintText = 'Search bills, customers, or type a command…',
    this.maxHeight = 460,
  });

  final List<CommandItem> items;
  final String hintText;
  final double maxHeight;

  @override
  State<CommandPalette> createState() => _CommandPaletteState();
}

class _CommandPaletteState extends State<CommandPalette> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  int _selected = 0;
  List<CommandItem> _results = const [];

  @override
  void initState() {
    super.initState();
    _results = rankCommands(widget.items, '');
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    setState(() {
      _results = rankCommands(widget.items, value);
      _selected = 0;
    });
  }

  void _move(int delta) {
    if (_results.isEmpty) return;
    setState(() {
      _selected = (_selected + delta) % _results.length;
      if (_selected < 0) _selected += _results.length;
    });
    _ensureVisible();
  }

  void _ensureVisible() {
    // Rows are ~48 px; keep the selection inside the scroll viewport.
    if (!_scrollController.hasClients) return;
    const rowExtent = 48.0;
    final position = _scrollController.position;
    final target = _selected * rowExtent;
    if (target < position.pixels) {
      _scrollController.jumpTo(target);
    } else if (target + rowExtent >
        position.pixels + position.viewportDimension) {
      _scrollController.jumpTo(target + rowExtent - position.viewportDimension);
    }
  }

  void _run(CommandItem item) {
    Navigator.of(context).pop();
    item.onRun();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _move(1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        _move(-1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        if (_results.isNotEmpty) _run(_results[_selected]);
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Group in enum order, preserving rank order inside a group.
    final grouped = <CommandGroup, List<CommandItem>>{};
    for (final item in _results) {
      grouped.putIfAbsent(item.group, () => []).add(item);
    }

    var flatIndex = 0;
    final rows = <Widget>[];
    for (final entry in grouped.entries) {
      rows.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Space.sm,
            Space.xs,
            Space.sm,
            Space.xxs,
          ),
          child: Text(
            entry.key.label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
          ),
        ),
      );
      for (final item in entry.value) {
        final index = flatIndex++;
        rows.add(
          _CommandRow(
            item: item,
            selected: index == _selected,
            onHover: () => setState(() => _selected = index),
            onRun: () => _run(item),
          ),
        );
      }
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: DesktopSizes.paletteWidth,
        maxHeight: widget.maxHeight,
      ),
      child: Material(
        color: scheme.surfaceContainerHigh,
        elevation: 12,
        shadowColor: Colors.black.withValues(alpha: 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.lg),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: Focus(
          onKeyEvent: _onKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(Space.md, 0, Space.sm, 0),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: scheme.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, size: 20, color: scheme.primary),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        autofocus: true,
                        onChanged: _onQueryChanged,
                        textInputAction: TextInputAction.go,
                        style: theme.textTheme.bodyMedium,
                        decoration: InputDecoration(
                          hintText: widget.hintText,
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: Space.lg,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: Space.xs),
                    _HintPill(label: 'Esc'),
                  ],
                ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              Flexible(
                child: rows.isEmpty
                    ? _EmptyPalette(query: _controller.text)
                    : ListView(
                        controller: _scrollController,
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(bottom: Space.xs),
                        children: rows,
                      ),
              ),
              Divider(height: 1, color: scheme.outlineVariant),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Space.sm,
                  vertical: Space.xs,
                ),
                child: Row(
                  children: [
                    for (final (keys, label) in [
                      ('↑↓', 'navigate'),
                      ('↵', 'open'),
                      ('esc', 'close'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: Space.sm),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _HintPill(label: keys),
                            const SizedBox(width: 4),
                            Text(
                              label,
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
        ),
      ),
    );
  }
}

class _CommandRow extends StatelessWidget {
  const _CommandRow({
    required this.item,
    required this.selected,
    required this.onHover,
    required this.onRun,
  });

  final CommandItem item;
  final bool selected;
  final VoidCallback onHover;
  final VoidCallback onRun;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: 1),
      child: MouseRegion(
        onEnter: (_) => onHover(),
        child: Material(
          color: selected
              ? scheme.primaryContainer.withValues(alpha: 0.55)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(Radii.sm),
          child: InkWell(
            onTap: onRun,
            borderRadius: BorderRadius.circular(Radii.sm),
            hoverColor: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: Space.sm,
                vertical: 7,
              ),
              child: Row(
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected
                          ? scheme.primary.withValues(alpha: 0.15)
                          : scheme.surfaceContainerHighest.withValues(
                              alpha: 0.7,
                            ),
                      borderRadius: BorderRadius.circular(Radii.sm),
                    ),
                    child: Icon(
                      item.icon,
                      size: 17,
                      color: selected
                          ? scheme.onPrimaryContainer
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: Space.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? scheme.onPrimaryContainer
                                : scheme.onSurface,
                          ),
                        ),
                        if (item.subtitle != null)
                          Text(
                            item.subtitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (item.shortcut != null) ...[
                    const SizedBox(width: Space.xs),
                    _HintPill(label: item.shortcut!),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyPalette extends StatelessWidget {
  const _EmptyPalette({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.all(Space.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.search_off_rounded,
            size: 30,
            color: scheme.onSurfaceVariant,
          ),
          const SizedBox(height: Space.xs),
          Text(
            query.trim().isEmpty ? 'Nothing to run yet' : 'No matches',
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 2),
          Text(
            query.trim().isEmpty
                ? 'Commands appear here as the app grows.'
                : 'Try a shorter word, a bill number or a customer name.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _HintPill extends StatelessWidget {
  const _HintPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          fontSize: 10,
          color: scheme.onSurfaceVariant,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
