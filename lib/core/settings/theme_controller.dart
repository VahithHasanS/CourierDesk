import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../preferences/app_preferences.dart';
import '../providers/app_providers.dart';
import 'theme_settings.dart';

/// Owns the live theme settings and persists every change.
class ThemeController extends Notifier<ThemeSettings> {
  late AppPreferences _preferences;

  @override
  ThemeSettings build() {
    _preferences = ref.watch(appPreferencesProvider);
    return _preferences.loadThemeSettings();
  }

  void setMode(AppThemeMode mode) => _update(state.copyWith(mode: mode));

  void setPalette(AppPalette palette) =>
      _update(state.copyWith(palette: palette));

  void setAmoled(bool value) => _update(state.copyWith(amoled: value));

  void setDynamicColor(bool value) =>
      _update(state.copyWith(dynamicColor: value));

  void setTextScale(double value) =>
      _update(state.copyWith(textScale: value.clamp(0.85, 1.4)));

  void setDensity(AppDensity density) =>
      _update(state.copyWith(density: density));

  void setReduceMotion(bool value) =>
      _update(state.copyWith(reduceMotion: value));

  void reset() => _update(const ThemeSettings());

  Future<void> _update(ThemeSettings next) async {
    state = next;
    await _preferences.saveThemeSettings(next);
  }
}

final themeControllerProvider =
    NotifierProvider<ThemeController, ThemeSettings>(ThemeController.new);
