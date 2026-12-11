import 'package:shared_preferences/shared_preferences.dart';

import '../settings/theme_settings.dart';

/// Thin, synchronous-read wrapper around SharedPreferences.
/// Theme and onboarding flags are read before the first frame.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  static const _kOnboarding = 'onboarding_completed';
  static const _kThemeMode = 'theme_mode';
  static const _kPalette = 'theme_palette';
  static const _kAmoled = 'theme_amoled';
  static const _kDynamic = 'theme_dynamic';
  static const _kTextScale = 'theme_text_scale';
  static const _kDensity = 'theme_density';
  static const _kReduceMotion = 'theme_reduce_motion';
  static const _kCommissionBp = 'commission_rate_bp';
  static const _kBusinessName = 'business_name';

  bool get onboardingCompleted => _prefs.getBool(_kOnboarding) ?? false;

  Future<void> setOnboardingCompleted(bool value) =>
      _prefs.setBool(_kOnboarding, value);

  ThemeSettings loadThemeSettings() {
    final paletteName = _prefs.getString(_kPalette);
    final modeName = _prefs.getString(_kThemeMode);
    final densityName = _prefs.getString(_kDensity);
    return ThemeSettings(
      mode: AppThemeMode.values.firstWhere(
        (value) => value.name == modeName,
        orElse: () => AppThemeMode.system,
      ),
      palette: AppPalette.values.firstWhere(
        (value) => value.name == paletteName,
        orElse: () => AppPalette.indigoInk,
      ),
      amoled: _prefs.getBool(_kAmoled) ?? false,
      dynamicColor: _prefs.getBool(_kDynamic) ?? false,
      textScale: (_prefs.getDouble(_kTextScale) ?? 1).clamp(0.85, 1.4),
      density: AppDensity.values.firstWhere(
        (value) => value.name == densityName,
        orElse: () => AppDensity.comfortable,
      ),
      reduceMotion: _prefs.getBool(_kReduceMotion) ?? false,
    );
  }

  Future<void> saveThemeSettings(ThemeSettings settings) async {
    await Future.wait([
      _prefs.setString(_kThemeMode, settings.mode.name),
      _prefs.setString(_kPalette, settings.palette.name),
      _prefs.setBool(_kAmoled, settings.amoled),
      _prefs.setBool(_kDynamic, settings.dynamicColor),
      _prefs.setDouble(_kTextScale, settings.textScale),
      _prefs.setString(_kDensity, settings.density.name),
      _prefs.setBool(_kReduceMotion, settings.reduceMotion),
    ]);
  }

  /// Owner-confirmed default: 25% (ADR-014). Editable anytime in Settings;
  /// stored values always win over this default.
  static const int defaultCommissionRateBp = 2500;

  int? get commissionRateBp =>
      _prefs.getInt(_kCommissionBp) ?? defaultCommissionRateBp;

  Future<void> setCommissionRateBp(int? value) async {
    if (value == null) {
      await _prefs.remove(_kCommissionBp);
    } else {
      await _prefs.setInt(_kCommissionBp, value);
    }
  }

  String get businessName =>
      _prefs.getString(_kBusinessName) ?? 'PC-4 Courier Desk';

  Future<void> setBusinessName(String value) =>
      _prefs.setString(_kBusinessName, value);
}
