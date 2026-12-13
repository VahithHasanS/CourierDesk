import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// UI-only preferences for the desktop layout: pane widths, and later grid
/// column layouts and saved views.
///
/// Kept separate from `AppPreferences` (business, theme and reminder flags) so
/// layout state can be cleared or ignored without touching business data.
class UiPreferences {
  UiPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _splitPrefix = 'desktop.split.';
  static const _gridPrefix = 'desktop.grid.';
  static const _viewsPrefix = 'desktop.views.';
  static const _kDashboardHidden = 'desktop.dashboard.hidden';
  static const _draftPrefix = 'desktop.draft.';
  static const _kRecentCommands = 'desktop.palette.recent';
  static const _maxRecent = 8;

  /// Width of the master pane for a screen, or null when never changed.
  ///
  /// Invalid stored values (NaN, infinity, negatives) are ignored so a corrupt
  /// preference can never break the layout.
  double? splitterWidth(String key) {
    final value = _prefs.getDouble('$_splitPrefix$key');
    if (value == null || !value.isFinite || value <= 0) return null;
    return value;
  }

  Future<void> setSplitterWidth(String key, double width) {
    if (!width.isFinite || width <= 0) return Future.value();
    return _prefs.setDouble('$_splitPrefix$key', width);
  }

  /// Forgets one screen's splitter width (used by a layout reset).
  Future<void> clearSplitterWidth(String key) =>
      _prefs.remove('$_splitPrefix$key');

  /// Persisted layout (column order, widths, hidden columns, sort) of a
  /// desktop grid, or null when it was never customised.
  Map<String, Object?>? gridLayout(String key) {
    final raw = _prefs.getString('$_gridPrefix$key');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? decoded.cast<String, Object?>() : null;
    } on FormatException {
      return null;
    }
  }

  /// Saves a grid layout. Corrupt or partial values are tolerated on read, so
  /// a failed write can never break the grid.
  Future<void> setGridLayout(String key, Map<String, Object?> layout) =>
      _prefs.setString('$_gridPrefix$key', jsonEncode(layout));

  /// Forgets one grid's layout (the "reset columns" action).
  Future<void> clearGridLayout(String key) => _prefs.remove('$_gridPrefix$key');

  /// Dashboard sections the user hid (by name).
  Set<String> hiddenDashboardSections() =>
      (_prefs.getStringList(_kDashboardHidden) ?? const []).toSet();

  Future<void> setHiddenDashboardSections(Set<String> sections) =>
      _prefs.setStringList(_kDashboardHidden, sections.toList()..sort());

  /// Saved workspaces views for a screen (filters, sort, columns).
  List<Map<String, Object?>> savedViews(String key) {
    final raw = _prefs.getString('$_viewsPrefix$key');
    if (raw == null) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return [
        for (final entry in decoded)
          if (entry is Map) entry.cast<String, Object?>(),
      ];
    } on FormatException {
      return const [];
    }
  }

  Future<void> setSavedViews(String key, List<Map<String, Object?>> views) =>
      _prefs.setString('$_viewsPrefix$key', jsonEncode(views));

  /// A composer draft (unsaved form) for a kind, or null.
  Map<String, Object?>? composerDraft(String key) {
    final raw = _prefs.getString('$_draftPrefix$key');
    if (raw == null) return null;
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map ? decoded.cast<String, Object?>() : null;
    } on FormatException {
      return null;
    }
  }

  Future<void> setComposerDraft(String key, Map<String, Object?> draft) =>
      _prefs.setString('$_draftPrefix$key', jsonEncode(draft));

  Future<void> clearComposerDraft(String key) =>
      _prefs.remove('$_draftPrefix$key');

  /// Most recently run palette commands, newest first.
  List<String> get recentCommandIds =>
      _prefs.getStringList(_kRecentCommands) ?? const [];

  /// Records a run command: de-duplicated, newest first, capped.
  Future<void> addRecentCommand(String id) {
    final next = [
      id,
      for (final existing in recentCommandIds)
        if (existing != id) existing,
    ].take(_maxRecent).toList();
    return _prefs.setStringList(_kRecentCommands, next);
  }

  /// Forgets every remembered layout value.
  Future<void> clearAll() async {
    for (final key in _prefs.getKeys().toList()) {
      if (key.startsWith(_splitPrefix) ||
          key.startsWith(_gridPrefix) ||
          key.startsWith(_viewsPrefix) ||
          key.startsWith(_draftPrefix) ||
          key == _kDashboardHidden ||
          key == _kRecentCommands) {
        await _prefs.remove(key);
      }
    }
  }
}
