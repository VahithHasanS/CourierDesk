import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/demo/models.dart';
import '../../../core/providers/app_providers.dart';
import '../../bills/presentation/bills_screen.dart'
    show BookingFilter, BulkFilter;

/// Date window of the bills list.
enum BillsDatePreset {
  all('All dates'),
  today('Today'),
  week('Last 7 days'),
  month('This month'),
  custom('Custom…');

  const BillsDatePreset(this.label);

  final String label;

  static BillsDatePreset byName(String? name) => values.firstWhere(
    (value) => value.name == name,
    orElse: () => BillsDatePreset.all,
  );
}

/// A named filter state for the desktop Bills workspace.
///
/// It stores the filters, the Small/Bulk tab and a snapshot of the grid layout
/// (column order/widths/hidden/sort) so applying a view restores exactly what
/// the user saved. Views are local to the device and are **not** synced.
@immutable
class BillsSavedView {
  const BillsSavedView({
    required this.id,
    required this.name,
    this.query = '',
    this.datePreset = BillsDatePreset.all,
    this.rangeStart,
    this.rangeEnd,
    this.source,
    this.paymentFilter = BookingFilter.all,
    this.bulkFilter = BulkFilter.all,
    this.kind = BillKind.small,
    this.gridLayout,
  });

  final String id;
  final String name;
  final String query;
  final BillsDatePreset datePreset;
  final DateTime? rangeStart;
  final DateTime? rangeEnd;
  final String? source;
  final BookingFilter paymentFilter;
  final BulkFilter bulkFilter;
  final BillKind kind;

  /// The `DesktopGridLayout.toJson()` snapshot (sort + columns), replayed into
  /// the grid's preference key when the view is applied.
  final Map<String, Object?>? gridLayout;

  DateTimeRange? get range => rangeStart == null || rangeEnd == null
      ? null
      : DateTimeRange(start: rangeStart!, end: rangeEnd!);

  BillsSavedView copyWith({String? name}) => BillsSavedView(
    id: id,
    name: name ?? this.name,
    query: query,
    datePreset: datePreset,
    rangeStart: rangeStart,
    rangeEnd: rangeEnd,
    source: source,
    paymentFilter: paymentFilter,
    bulkFilter: bulkFilter,
    kind: kind,
    gridLayout: gridLayout,
  );

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'query': query,
    'date': datePreset.name,
    if (rangeStart != null) 'from': rangeStart!.toIso8601String(),
    if (rangeEnd != null) 'to': rangeEnd!.toIso8601String(),
    if (source != null) 'source': source,
    'payment': paymentFilter.name,
    'bulk': bulkFilter.name,
    'kind': kind.name,
    if (gridLayout != null) 'grid': gridLayout,
  };

  /// Tolerant parse: a corrupt or partial entry returns null and is skipped,
  /// never breaking the workspace.
  static BillsSavedView? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    if (id is! String || id.isEmpty || name is! String || name.isEmpty) {
      return null;
    }
    DateTime? date(Object? value) =>
        value is String ? DateTime.tryParse(value) : null;
    final grid = json['grid'];
    return BillsSavedView(
      id: id,
      name: name,
      query: json['query'] is String ? json['query'] as String : '',
      datePreset: BillsDatePreset.byName(json['date'] as String?),
      rangeStart: date(json['from']),
      rangeEnd: date(json['to']),
      source: json['source'] is String ? json['source'] as String : null,
      paymentFilter: BookingFilter.values.firstWhere(
        (value) => value.name == json['payment'],
        orElse: () => BookingFilter.all,
      ),
      bulkFilter: BulkFilter.values.firstWhere(
        (value) => value.name == json['bulk'],
        orElse: () => BulkFilter.all,
      ),
      kind: BillKind.values.firstWhere(
        (value) => value.name == json['kind'],
        orElse: () => BillKind.small,
      ),
      gridLayout: grid is Map ? grid.cast<String, Object?>() : null,
    );
  }
}

/// Saved views of the desktop Bills workspace, persisted locally.
class BillsSavedViewsController extends Notifier<List<BillsSavedView>> {
  static const storageKey = 'bills-views';
  static const _prefsKey = 'views.bills';

  @override
  List<BillsSavedView> build() {
    final raw = ref.read(uiPreferencesProvider).savedViews(_prefsKey);
    return [for (final entry in raw) ?BillsSavedView.fromJson(entry)];
  }

  Future<void> _persist(List<BillsSavedView> views) async {
    state = views;
    await ref.read(uiPreferencesProvider).setSavedViews(_prefsKey, [
      for (final view in views) view.toJson(),
    ]);
  }

  /// Adds (or replaces, by name) a view and returns it.
  Future<BillsSavedView> save(BillsSavedView view) async {
    final next = [
      for (final existing in state)
        if (existing.name != view.name) existing,
      view,
    ];
    await _persist(next);
    return view;
  }

  Future<void> rename(String id, String name) => _persist([
    for (final view in state)
      if (view.id == id) view.copyWith(name: name) else view,
  ]);

  Future<void> delete(String id) => _persist([
    for (final view in state)
      if (view.id != id) view,
  ]);

  /// A new unique id; the timestamp keeps it stable across restarts.
  static String newId() => 'v${DateTime.now().microsecondsSinceEpoch}';
}

final billsSavedViewsProvider =
    NotifierProvider<BillsSavedViewsController, List<BillsSavedView>>(
      BillsSavedViewsController.new,
    );
