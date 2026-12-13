import 'package:flutter/widgets.dart';

/// One column of a [DesktopDataGrid].
///
/// Columns are data, not widgets: the grid owns width, order, visibility and
/// sorting, while [cell] only paints one value. That keeps the state that must
/// persist (see [DesktopGridLayout]) in one place.
@immutable
class DesktopGridColumn<T> {
  const DesktopGridColumn({
    required this.id,
    required this.label,
    required this.cell,
    this.width = 140,
    this.minWidth = 64,
    this.maxWidth = 480,
    this.numeric = false,
    this.sortable = true,
    this.sortKey,
    this.hideable = true,
    this.tooltip,
  });

  /// Stable id used in preferences, independent of the label or position.
  final String id;
  final String label;
  final Widget Function(BuildContext context, T row) cell;

  final double width;
  final double minWidth;
  final double maxWidth;

  /// Right-aligns the cell and uses tabular figures (money, counts, dates).
  final bool numeric;

  final bool sortable;

  /// Value used when sorting; defaults to the label so a column without a key
  /// still sorts deterministically instead of silently doing nothing.
  final Comparable<Object?> Function(T row)? sortKey;

  final bool hideable;
  final String? tooltip;
}

/// A row action, shown on hover/focus in the trailing cell and in the
/// right-click menu.
@immutable
class DesktopGridAction<T> {
  const DesktopGridAction({
    required this.id,
    required this.label,
    required this.icon,
    required this.onRun,
    this.destructive = false,
    this.available,
  });

  final String id;
  final String label;
  final IconData icon;
  final void Function(BuildContext context, T row) onRun;
  final bool destructive;

  /// Extra availability rule; a disabled action is hidden from the row but
  /// still listed (disabled) in the context menu with the reason.
  final bool Function(T row)? available;
}

/// Which column is sorted, and how.
@immutable
class DesktopGridSort {
  const DesktopGridSort(this.columnId, {this.ascending = true});

  final String columnId;
  final bool ascending;

  DesktopGridSort flip() => DesktopGridSort(columnId, ascending: !ascending);

  Map<String, Object?> toJson() => {'column': columnId, 'asc': ascending};

  static DesktopGridSort? fromJson(Object? json) {
    if (json is! Map) return null;
    final column = json['column'];
    if (column is! String || column.isEmpty) return null;
    return DesktopGridSort(column, ascending: json['asc'] != false);
  }

  @override
  bool operator ==(Object other) =>
      other is DesktopGridSort &&
      other.columnId == columnId &&
      other.ascending == ascending;

  @override
  int get hashCode => Object.hash(columnId, ascending);
}

/// Persisted per-grid customisation: widths, order, hidden columns and sort.
///
/// Parsing is tolerant on purpose: a preference written by an older build (or
/// a corrupt value) falls back to the defaults column by column.
@immutable
class DesktopGridLayout {
  const DesktopGridLayout({
    this.widths = const {},
    this.order = const [],
    this.hidden = const {},
    this.sort,
  });

  final Map<String, double> widths;
  final List<String> order;
  final Set<String> hidden;
  final DesktopGridSort? sort;

  static DesktopGridLayout? fromJson(Map<String, Object?>? json) {
    if (json == null) return null;
    final widths = <String, double>{};
    final rawWidths = json['widths'];
    if (rawWidths is Map) {
      for (final entry in rawWidths.entries) {
        final value = entry.value;
        if (entry.key is String &&
            value is num &&
            value.isFinite &&
            value > 0) {
          widths[entry.key as String] = value.toDouble();
        }
      }
    }
    final order = <String>[];
    final rawOrder = json['order'];
    if (rawOrder is List) {
      for (final value in rawOrder) {
        if (value is String) order.add(value);
      }
    }
    final hidden = <String>{};
    final rawHidden = json['hidden'];
    if (rawHidden is List) {
      for (final value in rawHidden) {
        if (value is String) hidden.add(value);
      }
    }
    return DesktopGridLayout(
      widths: widths,
      order: order,
      hidden: hidden,
      sort: DesktopGridSort.fromJson(json['sort']),
    );
  }

  Map<String, Object?> toJson() => {
    'widths': widths,
    'order': order,
    'hidden': hidden.toList()..sort(),
    if (sort != null) 'sort': sort!.toJson(),
  };

  DesktopGridLayout copyWith({
    Map<String, double>? widths,
    List<String>? order,
    Set<String>? hidden,
    DesktopGridSort? sort,
    bool clearSort = false,
  }) {
    return DesktopGridLayout(
      widths: widths ?? this.widths,
      order: order ?? this.order,
      hidden: hidden ?? this.hidden,
      sort: clearSort ? null : (sort ?? this.sort),
    );
  }
}
