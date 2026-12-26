import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/app_providers.dart';
import '../../../app/theme/app_tokens.dart';
import '../../../app/theme/desktop_theme.dart';

/// Layout-only master–detail scaffold used by the desktop (and wide tablet)
/// workspaces.
///
/// - below [compactBreakpoint] only the master is shown (the caller pushes the
///   detail route, exactly as mobile does today);
/// - at or above it, master and detail sit side by side with a draggable,
///   keyboard-adjustable splitter whose width is remembered per [storageKey];
/// - at or above [asideBreakpoint] an optional [aside] column appears.
///
/// It owns layout, not selection: the caller passes what is selected.
class MasterDetailScaffold extends ConsumerStatefulWidget {
  const MasterDetailScaffold({
    super.key,
    required this.storageKey,
    required this.master,
    required this.detail,
    this.detailPlaceholder,
    this.aside,
    this.masterMin = 360,
    this.masterMax = 560,
    this.masterInitial = 440,
    this.detailMin = 420,
    this.asideWidth = DesktopSizes.aside,
    this.compactBreakpoint = 1000,
    this.asideBreakpoint = 1800,
    this.onDetailClosed,
  });

  /// Preferences namespace for this screen, e.g. `bills`.
  final String storageKey;

  final Widget master;

  /// The selected detail, or null to show [detailPlaceholder].
  final Widget? detail;
  final Widget? detailPlaceholder;

  /// Optional third column (summary/health) at ultra width.
  final Widget? aside;

  final double masterMin;
  final double masterMax;
  final double masterInitial;

  /// Width the detail pane keeps before the master is allowed to grow further.
  final double detailMin;
  final double asideWidth;

  final double compactBreakpoint;
  final double asideBreakpoint;

  /// Called after the detail pane disappears (e.g. to clear the selection).
  final VoidCallback? onDetailClosed;

  @override
  ConsumerState<MasterDetailScaffold> createState() =>
      MasterDetailScaffoldState();
}

class MasterDetailScaffoldState extends ConsumerState<MasterDetailScaffold> {
  late double _masterWidth = widget.masterInitial;
  final _masterFocus = FocusNode(debugLabel: 'master-detail-master');

  @override
  void initState() {
    super.initState();
    final saved = ref
        .read(uiPreferencesProvider)
        .splitterWidth(widget.storageKey);
    if (saved != null) _masterWidth = saved;
  }

  @override
  void didUpdateWidget(MasterDetailScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Closing the detail returns focus to the list, not to the top of the app.
    if (oldWidget.detail != null && widget.detail == null) {
      _masterFocus.requestFocus();
    }
  }

  @override
  void dispose() {
    _masterFocus.dispose();
    super.dispose();
  }

  double _maxMasterFor(double width) {
    final withAside = widget.aside != null && width >= widget.asideBreakpoint
        ? widget.asideWidth + 1
        : 0.0;
    final available = width - widget.detailMin - withAside - 1;
    return available < widget.masterMin
        ? widget.masterMin
        : available.clamp(widget.masterMin, widget.masterMax);
  }

  void _setWidth(double value, {required double width, bool persist = false}) {
    final clamped = value.clamp(widget.masterMin, _maxMasterFor(width));
    // Persist even when the live value already equals the final one: the drag
    // updates on every move and only the end event writes the preference.
    if (persist) {
      ref
          .read(uiPreferencesProvider)
          .setSplitterWidth(widget.storageKey, clamped);
    }
    if (clamped == _masterWidth) return;
    setState(() => _masterWidth = clamped);
  }

  void _resetWidth(double width) {
    _setWidth(widget.masterInitial, width: width, persist: true);
  }

  @override
  Widget build(BuildContext context) {
    // Ledger redesign: panes are sheets sitting on the desk surface.
    return ColoredBox(
      color: DesktopTheme.of(context).deskSurface,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final focus = Focus(focusNode: _masterFocus, child: widget.master);
          if (width < widget.compactBreakpoint) {
            // Compact: one pane. Selection pushes the detail route.
            return focus;
          }

          final showAside =
              widget.aside != null && width >= widget.asideBreakpoint;
          final maxMaster = _maxMasterFor(width);
          final masterWidth = _masterWidth.clamp(widget.masterMin, maxMaster);

          return Row(
            children: [
              SizedBox(width: masterWidth, child: focus),
              _Splitter(
                width: masterWidth,
                min: widget.masterMin,
                max: maxMaster,
                onChanged: (value) => _setWidth(value, width: width),
                onChangedEnd: (value) =>
                    _setWidth(value, width: width, persist: true),
                onReset: () => _resetWidth(width),
              ),
              Expanded(
                child:
                    widget.detail ??
                    widget.detailPlaceholder ??
                    const SizedBox.shrink(),
              ),
              if (showAside) ...[
                VerticalDivider(
                  width: 1,
                  color: DesktopTheme.of(context).panelBorder,
                ),
                SizedBox(width: widget.asideWidth, child: widget.aside),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// 1 px line, 8 px hit area, mouse drag + arrow keys + double-click reset.
class _Splitter extends StatefulWidget {
  const _Splitter({
    required this.width,
    required this.min,
    required this.max,
    required this.onChanged,
    required this.onChangedEnd,
    required this.onReset,
  });

  final double width;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;
  final ValueChanged<double> onChangedEnd;
  final VoidCallback onReset;

  @override
  State<_Splitter> createState() => _SplitterState();
}

class _SplitterState extends State<_Splitter> {
  final _focusNode = FocusNode(debugLabel: 'master-detail-splitter');
  bool _hovered = false;
  bool _focused = false;

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  double _dragStartX = 0;
  double _dragStartWidth = 0;

  /// Latest requested width. The parent rebuild may lag a frame behind rapid
  /// drag/key events, so the splitter remembers what it asked for.
  late double _value = widget.width;

  @override
  void didUpdateWidget(_Splitter oldWidget) {
    super.didUpdateWidget(oldWidget);
    _value = widget.width;
  }

  void _request(double value) {
    _value = value.clamp(widget.min, widget.max);
    widget.onChanged(_value);
  }

  static const double _step = 16;
  static const double _bigStep = 48;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final big =
        HardwareKeyboard.instance.isShiftPressed ||
        HardwareKeyboard.instance.isControlPressed;
    final step = big ? _bigStep : _step;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowLeft:
        _request(_value - step);
        widget.onChangedEnd(_value);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight:
        _request(_value + step);
        widget.onChangedEnd(_value);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.home:
        _request(widget.min);
        widget.onChangedEnd(_value);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.end:
        _request(widget.max);
        widget.onChangedEnd(_value);
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final active = _hovered || _focused;
    return Semantics(
      label: 'Resize list pane',
      hint: 'Drag, or use the arrow keys',
      child: MouseRegion(
        cursor: SystemMouseCursors.resizeColumn,
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: Focus(
          focusNode: _focusNode,
          onFocusChange: (focused) => setState(() => _focused = focused),
          onKeyEvent: _onKey,
          child: Listener(
            onPointerDown: (_) => _focusNode.requestFocus(),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              // Focus on pointer down: a tap is held back while a double tap
              // is still possible, but the arrow keys must work immediately.
              onHorizontalDragStart: (details) {
                _dragStartX = details.globalPosition.dx;
                _dragStartWidth = widget.width;
              },
              onHorizontalDragUpdate: (details) {
                _request(
                  _dragStartWidth + details.globalPosition.dx - _dragStartX,
                );
              },
              onHorizontalDragEnd: (_) => widget.onChangedEnd(_value),
              onDoubleTap: widget.onReset,
              child: SizedBox(
                width: 8,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 120),
                    width: active ? 2 : 1,
                    color: active
                        ? scheme.primary
                        : DesktopTheme.of(context).panelBorder,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
