import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../preferences/app_preferences.dart';
import '../preferences/ui_preferences.dart';

/// Overridden in `main` after SharedPreferences has loaded.
final appPreferencesProvider = Provider<AppPreferences>(
  (ref) =>
      throw UnimplementedError('appPreferencesProvider must be overridden'),
);

/// Layout-only preferences (pane widths, saved views) over the same store.
final uiPreferencesProvider = Provider<UiPreferences>(
  (ref) => UiPreferences(ref.watch(appPreferencesProvider).sharedPreferences),
);

/// The Drift database, opened in `main` after the first frame's worth of
/// preferences load. Null on web and in tests, where controllers simply
/// skip persistence and keep state in memory only.
final appDatabaseProvider = Provider<AppDatabase?>((ref) => null);
