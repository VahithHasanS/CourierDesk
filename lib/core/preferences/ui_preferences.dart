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
      if (key.startsWith(_splitPrefix) || key == _kRecentCommands) {
        await _prefs.remove(key);
      }
    }
  }
}
