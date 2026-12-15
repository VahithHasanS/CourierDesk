import 'dart:math' as math;

import 'package:flutter/gestures.dart' show kDoubleTapTimeout;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../../../providers/app_providers.dart';
import '../../../preferences/ui_preferences.dart';
import '../../../../app/theme/app_tokens.dart';
import '../../../../app/theme/desktop_theme.dart';
import 'data_grid_models.dart';

export 'data_grid_models.dart';

/// The desktop data grid: virtualised rows and columns, sticky header, pinned
/// first column, sortable/resizable/reorderable/hideable columns, keyboard
/// navigation, hover actions and a context menu.
///
/// Built on `two_dimensional_scrollables` (ADR-028): only the visible cells
/// are built, so 10 000 bills cost the same as 10 on screen. Column layout and
/// sort are persisted per [storageKey] through [UiPreferences]; row selection
/// is owned by the caller so batch actions can read it.
class DesktopDataGrid<T> extends ConsumerStatefulWidget {
  const DesktopDataGrid({
    super.key,
    required this.storageKey,
    required this.columns,
    required this.rows,
    required this.rowKey,
    this.selectedKeys = const {},
    this.onSelectionChanged,
    this.onRowActivate,
    this.actions = const [],
    this.loading = false,
    this.errorMessage,
    this.onRetry,
    this.emptyTitle = 'Nothing here yet',
    this.emptyMessage = 'New records will appear here.',
    this.emptyIcon = Icons.inbox_outlined,
    this.emptyAction,
    this.headerHeight = DesktopSizes.rowCompact,
    this.onRowContextMenu,
  });

  /// Preferences namespace, e.g. `bills`.
  final String storageKey;
  final List<DesktopGridColumn<T>> columns;
  final List<T> rows;

  /// Stable identity of a row (used for selection and persistence).
  final String Function(T row) rowKey;

  final Set<String> selectedKeys;
  final ValueChanged<Set<String>>? onSelectionChanged;

  /// Enter / double click / single click when there is no selection handler.
  final ValueChanged<T>? onRowActivate;

  final List<DesktopGridAction<T>> actions;

  final bool loading;
  final String? errorMessage;
  final VoidCallback? onRetry;

  final String emptyTitle;
  final String emptyMessage;
  final IconData emptyIcon;
  final Widget? emptyAction;

  final double headerHeight;

  /// Extra menu entries appended to the row context menu.
  final List<PopupMenuEntry<String>>? onRowContextMenu;

  @override
  ConsumerState<DesktopDataGrid<T>> createState() => _DesktopDataGridState<T>();
}

class _DesktopDataGridState<T> extends ConsumerState<DesktopDataGrid<T>> {
  late DesktopGridLayout _layout;
  final _vertical = ScrollController();
  final _horizontal = ScrollController();
  final _focusNode = FocusNode(debugLabel: 'desktop-data-grid');

  int _focusedRow = 0;
  int? _hoveredRow;
  double? _dragWidth;

  /// Pane width from the enclosing [LayoutBuilder]; drives column fitting.
  double? _fitAvailable;

  /// Widths scaled to the current pane for this layout pass.
  List<double>? _fittedWidths;

  /// Last row click, for manual double-click detection (see [_handleRowTap]).
  DateTime? _lastRowTapAt;
  String? _lastRowTapKey;

  @override
  void initState() {
    super.initState();
    final stored = ref
        .read(uiPreferencesProvider)
        .gridLayout(widget.storageKey);
    _layout = DesktopGridLayout.fromJson(stored) ?? const DesktopGridLayout();
  }

  @override
  void didUpdateWidget(DesktopDataGrid<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.rows.length != widget.rows.length) {
      _focusedRow = _focusedRow.clamp(0, math.max(0, widget.rows.length - 1));
    }
  }

  @override
  void dispose() {
    _vertical.dispose();
    _horizontal.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _persist() {
    ref
        .read(uiPreferencesProvider)
        .setGridLayout(widget.storageKey, _layout.toJson());
  }

  // ---------------------------------------------------------------------
  // Column layout
  // ---------------------------------------------------------------------

  /// All columns in the user's order (unknown columns keep their declaration
  /// order at the end).
  List<DesktopGridColumn<T>> get _orderedColumns {
    final byId = {for (final column in widget.columns) column.id: column};
    final ordered = <DesktopGridColumn<T>>[];
    for (final id in _layout.order) {
      final column = byId.remove(id);
      if (column != null) ordered.add(column);
    }
    ordered.addAll(byId.values);
    return ordered;
  }

  List<DesktopGridColumn<T>> get _visibleColumns => _orderedColumns
      .where((column) => !_layout.hidden.contains(column.id))
      .toList();

  double _baseColumnWidth(DesktopGridColumn<T> column) =>
      (_layout.widths[column.id] ?? column.width).clamp(
        column.minWidth,
        column.maxWidth,
      );

  double _columnWidth(DesktopGridColumn<T> column) {
    final fitted = _fittedWidths;
    if (fitted != null) {
      final index = _visibleColumns.indexOf(column);
      if (index >= 0 && index < fitted.length) return fitted[index];
    }
    return _baseColumnWidth(column);
  }

  /// Scales the columns to the pane so no column is ever cut off at the edge.
  ///
  /// The user's widths stay the base (relative choices survive). Columns are
  /// grown to fill an under-used pane, shrunk to fit an over-wide one — first
  /// down to a header floor (so labels like "Outstanding" never turn into
  /// "Out…"), then, only if the pane still cannot hold them, down to each
  /// column's header floor. When the floors do not fit the grid keeps the
  /// user's widths and scrolls instead of ellipsising its own headers.
  List<double>? _fitColumns(
    List<DesktopGridColumn<T>> columns,
    double actionsWidth,
  ) {
    final available = _fitAvailable;
    if (available == null || columns.isEmpty) return null;
    final target = available - actionsWidth;
    final minimums = [for (final column in columns) column.minWidth];
    if (target < minimums.fold<double>(0, (sum, width) => sum + width)) {
      return null;
    }
    final widths = [for (final column in columns) _baseColumnWidth(column)];
    return _fitPass(widths, columns, target);
  }

  /// One proportional pass: moves every column toward [target] within its
  /// slack, so the user's proportions survive and no column is starved. The
  /// floor is the header width, never less — a column that would ellipsise its
  /// own label stays out of the fit and the grid scrolls instead.
  List<double> _fitPass(
    List<double> widths,
    List<DesktopGridColumn<T>> columns,
    double target,
  ) {
    for (var pass = 0; pass < 4; pass++) {
      final diff = target - widths.fold<double>(0, (sum, width) => sum + width);
      if (diff.abs() < 0.5) break;
      var slackTotal = 0.0;
      final slack = <double>[];
      for (var i = 0; i < widths.length; i++) {
        final column = columns[i];
        final value = diff > 0
            ? column.maxWidth - widths[i]
            : widths[i] - _headerFloor(column);
        final clamped = value < 0 ? 0.0 : value;
        slack.add(clamped);
        slackTotal += clamped;
      }
      if (slackTotal <= 0) break;
      for (var i = 0; i < widths.length; i++) {
        if (slack[i] <= 0) continue;
        final column = columns[i];
        widths[i] = (widths[i] + diff * (slack[i] / slackTotal)).clamp(
          _headerFloor(column),
          column.maxWidth,
        );
      }
    }
    return widths;
  }

  /// Widest a column may go before its header would ellipsise.
  double _headerFloor(DesktopGridColumn<T> column) =>
      (column.label.length * 7.0 + 36).clamp(column.minWidth, column.maxWidth);

  void _updateLayout(DesktopGridLayout next) {
    setState(() => _layout = next);
    _persist();
  }

  void _toggleSort(DesktopGridColumn<T> column) {
    if (!column.sortable || column.sortKey == null) return;
    final current = _layout.sort;
    if (current == null || current.columnId != column.id) {
      _updateLayout(_layout.copyWith(sort: DesktopGridSort(column.id)));
    } else if (current.ascending) {
      _updateLayout(_layout.copyWith(sort: current.flip()));
    } else {
      _updateLayout(_layout.copyWith(clearSort: true));
    }
  }

  void _moveColumn(DesktopGridColumn<T> column, int delta) {
    final order = [for (final c in _orderedColumns) c.id];
    final index = order.indexOf(column.id);
    final target = index + delta;
    if (index < 0 || target < 0 || target >= order.length) return;
    order.removeAt(index);
    order.insert(target, column.id);
    _updateLayout(_layout.copyWith(order: order));
  }

  void _resetColumns() {
    ref.read(uiPreferencesProvider).clearGridLayout(widget.storageKey);
    setState(() => _layout = const DesktopGridLayout());
  }

  void _resize(DesktopGridColumn<T> column, double dx) {
    final base = _dragWidth ?? _columnWidth(column);
    final width = (base + dx).clamp(column.minWidth, column.maxWidth);
    _dragWidth = width;
    setState(() {
      _layout = _layout.copyWith(widths: {..._layout.widths, column.id: width});
    });
  }

  void _endResize() {
    _dragWidth = null;
    _persist();
  }

  // ---------------------------------------------------------------------
  // Rows
  // ---------------------------------------------------------------------

  List<T> get _sortedRows {
    final sort = _layout.sort;
    if (sort == null) return widget.rows;
    DesktopGridColumn<T>? column;
    for (final candidate in widget.columns) {
      if (candidate.id == sort.columnId) column = candidate;
    }
    final key = column?.sortKey;
    if (key == null) return widget.rows;
    final sorted = [...widget.rows];
    sorted.sort((a, b) {
      final result = key(a).compareTo(key(b));
      return sort.ascending ? result : -result;
    });
    return sorted;
  }

  void _select(T row, {required bool toggle}) {
    final key = widget.rowKey(row);
    final handler = widget.onSelectionChanged;
    if (handler == null) {
      widget.onRowActivate?.call(row);
      return;
    }
    if (toggle) {
      final next = {...widget.selectedKeys};
      if (!next.remove(key)) next.add(key);
      handler(next);
    } else {
      handler({key});
    }
  }

  /// Selects a row, or activates it on a second click within
  /// [kDoubleTapTimeout].
  ///
  /// A `GestureDetector.onDoubleTap` would keep every single click waiting for
  /// its timeout before selecting; tracking the two clicks ourselves keeps
  /// selection immediate.
  void _handleRowTap(T row, int dataIndex) {
    _focusNode.requestFocus();
    setState(() => _focusedRow = dataIndex);
    final key = widget.rowKey(row);
    final now = DateTime.now();
    final isDoubleTap =
        _lastRowTapKey == key &&
        _lastRowTapAt != null &&
        now.difference(_lastRowTapAt!) <= kDoubleTapTimeout;
    _lastRowTapAt = isDoubleTap ? null : now;
    _lastRowTapKey = isDoubleTap ? null : key;
    if (isDoubleTap) {
      widget.onRowActivate?.call(row);
      return;
    }
    _select(
      row,
      toggle:
          widget.onSelectionChanged != null &&
          (HardwareKeyboard.instance.isControlPressed ||
              HardwareKeyboard.instance.isMetaPressed),
    );
  }

  void _moveFocus(int delta) {
    final rows = _sortedRows;
    if (rows.isEmpty) return;
    final next = (_focusedRow + delta).clamp(0, rows.length - 1);
    if (next == _focusedRow) return;
    setState(() => _focusedRow = next);
    _ensureVisible(next);
  }

  void _ensureVisible(int index) {
    if (!_vertical.hasClients) return;
    final extent = _rowExtent(context);
    final top = widget.headerHeight + index * extent;
    final bottom = top + extent;
    final position = _vertical.position;
    if (top < position.pixels) {
      _vertical.animateTo(
        math.max(0, top),
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    } else if (bottom > position.pixels + position.viewportDimension) {
      _vertical.animateTo(
        bottom - position.viewportDimension,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
      );
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final rows = _sortedRows;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
        _moveFocus(1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
        _moveFocus(-1);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.home:
        _moveFocus(-_focusedRow);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.end:
        _moveFocus(rows.length - 1 - _focusedRow);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter:
      case LogicalKeyboardKey.numpadEnter:
        if (_focusedRow < rows.length) {
          widget.onRowActivate?.call(rows[_focusedRow]);
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.space:
        if (_focusedRow < rows.length) {
          _select(rows[_focusedRow], toggle: true);
        }
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  // ---------------------------------------------------------------------
  // Layout helpers
  // ---------------------------------------------------------------------

  /// Row height grows with text scale so 200 % text never clips.
  double _rowExtent(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final desktop = DesktopTheme.of(context);
    return math.max(desktop.rowHeight, 22 * scale + 12);
  }

  double _headerExtent(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return math.max(widget.headerHeight, 20 * scale + 12);
  }

  Widget _rowBackground(
    BuildContext context, {
    required bool selected,
    required bool hovered,
    required bool focused,
  }) {
    final scheme = Theme.of(context).colorScheme;
    final desktop = DesktopTheme.of(context);
    final base = hovered ? desktop.hoverSurface : scheme.surface;
    final color = selected
        ? desktop.selectedSurface
        : focused
        ? Color.alphaBlend(scheme.primary.withValues(alpha: 0.07), base)
        : base;
    return ColoredBox(color: color);
  }

  // ---------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _fitAvailable = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : null;
        return _buildGrid(context);
      },
    );
  }

  Widget _buildGrid(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final columns = _visibleColumns;
    final rows = _sortedRows;
    final hasActions = widget.actions.isNotEmpty;
    _fittedWidths = _fitColumns(
      columns,
      hasActions ? 44.0 * widget.actions.length : 0,
    );
    final columnCount = columns.length + (hasActions ? 1 : 0);
    final rowExtent = _rowExtent(context);
    final headerExtent = _headerExtent(context);
    final ready =
        !widget.loading &&
        widget.errorMessage == null &&
        widget.rows.isNotEmpty;
    final skeletonRows = widget.loading ? 8 : 0;
    final dataRowCount = ready ? rows.length : skeletonRows;

    final table = TableView.builder(
      verticalDetails: ScrollableDetails.vertical(
        controller: _vertical,
        physics: const ClampingScrollPhysics(),
      ),
      horizontalDetails: ScrollableDetails.horizontal(
        controller: _horizontal,
        physics: const ClampingScrollPhysics(),
      ),
      rowCount: 1 + dataRowCount,
      columnCount: columnCount,
      pinnedRowCount: 1,
      pinnedColumnCount: 1,
      rowBuilder: (index) {
        if (index == 0) {
          return TableSpan(
            extent: FixedTableSpanExtent(headerExtent),
            backgroundDecoration: TableSpanDecoration(
              color: desktop.tableHeader,
              border: TableSpanBorder(
                trailing: BorderSide(color: desktop.panelBorder),
              ),
            ),
          );
        }
        final dataIndex = index - 1;
        return TableSpan(
          extent: FixedTableSpanExtent(rowExtent),
          // Pointer events can arrive while the grid is being disposed.
          onEnter: (_) {
            if (mounted) setState(() => _hoveredRow = dataIndex);
          },
          onExit: (_) {
            if (!mounted) return;
            if (_hoveredRow == dataIndex) setState(() => _hoveredRow = null);
          },
          backgroundDecoration: TableSpanDecoration(
            border: TableSpanBorder(
              trailing: BorderSide(
                color: desktop.rowDivider.withValues(alpha: 0.65),
                width: 0.5,
              ),
            ),
          ),
        );
      },
      columnBuilder: (index) {
        if (index == columnCount - 1 && hasActions) {
          return TableSpan(
            extent: FixedTableSpanExtent(44.0 * widget.actions.length),
          );
        }
        final column = columns[index];
        return TableSpan(
          extent: FixedTableSpanExtent(_columnWidth(column)),
          backgroundDecoration: TableSpanDecoration(
            border: TableSpanBorder(
              trailing: BorderSide(
                color: desktop.panelBorder.withValues(alpha: 0.75),
              ),
            ),
          ),
        );
      },
      cellBuilder: (context, vicinity) {
        final row = vicinity.row;
        final columnIndex = vicinity.column;
        if (row == 0) {
          return TableViewCell(child: _headerCell(context, columnIndex));
        }
        final dataIndex = row - 1;
        if (widget.loading) {
          return TableViewCell(child: _skeletonCell(context, columnIndex));
        }
        if (!ready || dataIndex >= rows.length) {
          return const TableViewCell(child: SizedBox.shrink());
        }
        return TableViewCell(
          child: _dataCell(context, rows[dataIndex], dataIndex, columnIndex),
        );
      },
    );

    // In fit mode the columns exactly fill the viewport, so a permanently
    // visible horizontal scrollbar would be a bar with nothing to scroll.
    // Show it only when the fit refused and the table really can pan.
    final fitsHorizontally = _fittedWidths != null;
    final scrolled = Scrollbar(
      controller: _horizontal,
      thumbVisibility: !fitsHorizontally,
      notificationPredicate: (notification) => notification.depth == 0,
      child: Scrollbar(
        controller: _vertical,
        thumbVisibility: true,
        notificationPredicate: (notification) => notification.depth == 0,
        child: table,
      ),
    );

    // The grid is a flat panel, not a floating table: hairline border, the
    // shared panel radius and a quiet inset from the pane edges. No shadow —
    // elevation on a dense table reads as noise, not hierarchy.
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        Space.xs,
        Space.xs,
        Space.xs,
        Space.sm,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.surface,
          borderRadius: BorderRadius.circular(Radii.md),
          border: Border.all(color: desktop.panelBorder),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Radii.md - 1),
          child: Semantics(
            label: 'Data grid',
            child: Focus(
              focusNode: _focusNode,
              onKeyEvent: _onKey,
              child: Stack(
                children: [
                  Positioned.fill(child: scrolled),
                  if (!ready && !widget.loading)
                    Positioned(
                      top: headerExtent,
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: Material(
                        color: desktop.panelSurface,
                        child: _statePanel(context),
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

  Widget _headerCell(BuildContext context, int index) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final columns = _visibleColumns;
    final hasActions = widget.actions.isNotEmpty;

    if (index == columns.length && hasActions) {
      return ColoredBox(
        color: desktop.tableHeader,
        child: Center(
          child: Icon(
            Icons.more_horiz_rounded,
            size: 16,
            color: scheme.onSurfaceVariant,
          ),
        ),
      );
    }

    final column = columns[index];
    final sort = _layout.sort;
    final sorted = sort?.columnId == column.id;

    return ColoredBox(
      color: desktop.tableHeader,
      child: Stack(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: column.sortable && column.sortKey != null
                ? () => _toggleSort(column)
                : null,
            child: Padding(
              padding: const EdgeInsets.only(left: Space.sm, right: 22),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      column.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: sorted
                            ? scheme.primary
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ),
                  if (sorted)
                    Icon(
                      sort!.ascending
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 12,
                      color: scheme.primary,
                    ),
                ],
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: _ColumnMenu<T>(
              column: column,
              sorted: sorted,
              sortAscending: sort?.ascending ?? true,
              canMoveLeft: index > 0,
              canMoveRight: index < columns.length - 1,
              onSort: () => _toggleSort(column),
              onMove: (delta) => _moveColumn(column, delta),
              onHide: column.hideable
                  ? () => _updateLayout(
                      _layout.copyWith(hidden: {..._layout.hidden, column.id}),
                    )
                  : null,
              onReset: _resetColumns,
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            child: _ResizeHandle(
              onDrag: (dx) => _resize(column, dx),
              onEnd: _endResize,
            ),
          ),
        ],
      ),
    );
  }

  Widget _skeletonCell(BuildContext context, int index) {
    final scheme = Theme.of(context).colorScheme;
    final columns = _visibleColumns;
    final width = index < columns.length
        ? _columnWidth(columns[index])
        : 44.0 * widget.actions.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: math.min(1, (width * 0.6) / width),
          child: Container(
            height: 10,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
        ),
      ),
    );
  }

  Widget _dataCell(
    BuildContext context,
    T row,
    int dataIndex,
    int columnIndex,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final desktop = DesktopTheme.of(context);
    final columns = _visibleColumns;
    final key = widget.rowKey(row);
    final selected = widget.selectedKeys.contains(key);
    final hovered = _hoveredRow == dataIndex;
    final focused = _focusedRow == dataIndex;

    final background = _rowBackground(
      context,
      selected: selected,
      hovered: hovered,
      focused: focused,
    );

    if (columnIndex == columns.length) {
      return GestureDetector(
        onSecondaryTapDown: (details) =>
            _showRowMenu(context, row, details.globalPosition),
        child: Stack(
          children: [
            Positioned.fill(child: background),
            if (hovered || focused || selected)
              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (final action in widget.actions)
                      if (action.available?.call(row) ?? true)
                        IconButton(
                          tooltip: action.label,
                          onPressed: () => action.onRun(context, row),
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 40,
                            height: 32,
                          ),
                          icon: Icon(
                            action.icon,
                            size: 16,
                            color: action.destructive
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                  ],
                ),
              ),
          ],
        ),
      );
    }

    final column = columns[columnIndex];
    final isFirst = columnIndex == 0;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _handleRowTap(row, dataIndex),
      onSecondaryTapDown: (details) {
        if (!widget.selectedKeys.contains(key)) {
          _select(row, toggle: false);
        }
        _showRowMenu(context, row, details.globalPosition);
      },
      child: Stack(
        children: [
          Positioned.fill(child: background),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isFirst ? Space.sm : Space.sm,
                0,
                Space.sm,
                0,
              ),
              child: Align(
                alignment: column.numeric
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
                child: DefaultTextStyle.merge(
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: selected
                        ? desktop.selectedForeground
                        : scheme.onSurface,
                    fontFeatures: column.numeric
                        ? const [FontFeature.tabularFigures()]
                        : null,
                  ),
                  child: column.cell(context, row),
                ),
              ),
            ),
          ),
          if (isFirst)
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              child: VerticalDivider(
                width: 1,
                color: desktop.panelBorder.withValues(alpha: 0.75),
              ),
            ),
          if (isFirst && selected)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 3,
              child: ColoredBox(color: scheme.primary),
            ),
        ],
      ),
    );
  }

  Future<void> _showRowMenu(
    BuildContext context,
    T row,
    Offset globalPosition,
  ) async {
    if (widget.actions.isEmpty) return;
    final overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox?;
    if (overlay == null) return;
    final selection = await showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        globalPosition & const Size(1, 1),
        Offset.zero & overlay.size,
      ),
      items: [
        for (final action in widget.actions)
          PopupMenuItem(
            value: action.id,
            enabled: action.available?.call(row) ?? true,
            child: Row(
              children: [
                Icon(
                  action.icon,
                  size: 16,
                  color: action.destructive
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
                const SizedBox(width: Space.xs),
                Text(action.label),
              ],
            ),
          ),
        ...?widget.onRowContextMenu,
      ],
    );
    if (selection == null || !context.mounted) return;
    for (final action in widget.actions) {
      if (action.id == selection && (action.available?.call(row) ?? true)) {
        action.onRun(context, row);
        return;
      }
    }
  }

  Widget _statePanel(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final error = widget.errorMessage;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Space.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(Radii.lg),
                  border: Border.all(color: context.palette.outlineSoft),
                ),
                child: Icon(
                  error != null
                      ? Icons.error_outline_rounded
                      : widget.emptyIcon,
                  size: 26,
                  color: error != null ? scheme.error : scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: Space.md),
              Text(
                error != null ? 'Could not load this list' : widget.emptyTitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                error ?? widget.emptyMessage,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
              if (error != null && widget.onRetry != null) ...[
                const SizedBox(height: Space.md),
                FilledButton.tonalIcon(
                  onPressed: widget.onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Try again'),
                ),
              ] else if (error == null && widget.emptyAction != null) ...[
                const SizedBox(height: Space.md),
                widget.emptyAction!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// The three-dot menu of a column header.
class _ColumnMenu<T> extends StatelessWidget {
  const _ColumnMenu({
    required this.column,
    required this.sorted,
    required this.sortAscending,
    required this.canMoveLeft,
    required this.canMoveRight,
    required this.onSort,
    required this.onMove,
    required this.onHide,
    required this.onReset,
  });

  final DesktopGridColumn<T> column;
  final bool sorted;
  final bool sortAscending;
  final bool canMoveLeft;
  final bool canMoveRight;
  final VoidCallback onSort;
  final ValueChanged<int> onMove;
  final VoidCallback? onHide;
  final VoidCallback onReset;

  bool get _sortable => column.sortable && column.sortKey != null;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopupMenuButton<String>(
      tooltip: 'Column options',
      padding: EdgeInsets.zero,
      iconSize: 16,
      splashRadius: 14,
      icon: Icon(
        Icons.more_vert_rounded,
        size: 16,
        color: scheme.onSurfaceVariant,
      ),
      onSelected: (value) {
        switch (value) {
          case 'sort':
            onSort();
          case 'left':
            onMove(-1);
          case 'right':
            onMove(1);
          case 'hide':
            onHide?.call();
          case 'reset':
            onReset();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'sort',
          enabled: _sortable,
          child: Row(
            children: [
              Icon(
                sorted
                    ? (sortAscending
                          ? Icons.arrow_downward_rounded
                          : Icons.arrow_upward_rounded)
                    : Icons.sort_rounded,
                size: 16,
              ),
              const SizedBox(width: Space.xs),
              Text(
                sorted
                    ? (sortAscending ? 'Sort descending' : 'Clear sort')
                    : 'Sort ascending',
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'left',
          enabled: canMoveLeft,
          child: const Row(
            children: [
              Icon(Icons.arrow_back_rounded, size: 16),
              SizedBox(width: Space.xs),
              Text('Move left'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'right',
          enabled: canMoveRight,
          child: const Row(
            children: [
              Icon(Icons.arrow_forward_rounded, size: 16),
              SizedBox(width: Space.xs),
              Text('Move right'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'hide',
          enabled: onHide != null,
          child: const Row(
            children: [
              Icon(Icons.visibility_off_outlined, size: 16),
              SizedBox(width: Space.xs),
              Text('Hide column'),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: 'reset',
          child: Row(
            children: [
              Icon(Icons.restart_alt_rounded, size: 16),
              SizedBox(width: Space.xs),
              Text('Reset columns'),
            ],
          ),
        ),
      ],
    );
  }
}

/// 8 px hit area on the header's right edge.
class _ResizeHandle extends StatefulWidget {
  const _ResizeHandle({required this.onDrag, required this.onEnd});

  final ValueChanged<double> onDrag;
  final VoidCallback onEnd;

  @override
  State<_ResizeHandle> createState() => _ResizeHandleState();
}

class _ResizeHandleState extends State<_ResizeHandle> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => widget.onDrag(details.delta.dx),
        onHorizontalDragEnd: (_) => widget.onEnd(),
        child: SizedBox(
          width: 8,
          child: Center(
            child: Container(
              width: _hovered ? 2 : 1,
              color: _hovered ? scheme.primary : Colors.transparent,
            ),
          ),
        ),
      ),
    );
  }
}
