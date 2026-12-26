import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../platform/window_service.dart';
import '../settings/theme_settings.dart';

/// Thin, synchronous-read wrapper around SharedPreferences.
/// Theme and onboarding flags are read before the first frame.
class AppPreferences {
  AppPreferences(this._prefs);

  final SharedPreferences _prefs;

  /// The raw store, for facades that own a separate slice of preferences
  /// (`UiPreferences` keeps layout state out of this class).
  SharedPreferences get sharedPreferences => _prefs;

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
  static const _kAutoBackupEnabled = 'auto_backup_enabled';
  static const _kAutoBackupRetention = 'auto_backup_retention';
  static const _kAutoBackupLastAt = 'auto_backup_last_at';
  static const _kReminderFiredAt = 'reminder_fired_at';
  static const _kAppLockEnabled = 'app_lock_enabled';
  static const _kIdleLockMinutes = 'app_lock_idle_minutes';
  static const _kBillsGridView = 'bills_grid_view';
  static const _kCustomersGridView = 'customers_grid_view';

  /// SharedPreferences key for remembered desktop window geometry. Public so
  /// tests and future desktop settings can read/write it deliberately.
  static const windowBoundsKey = 'desktop.window_bounds';

  /// Automatic local backups (desktop; runs while the app is open).
  bool get autoBackupEnabled => _prefs.getBool(_kAutoBackupEnabled) ?? true;

  Future<void> setAutoBackupEnabled(bool value) =>
      _prefs.setBool(_kAutoBackupEnabled, value);

  /// How many automatic backups to keep.
  int get autoBackupRetention => _prefs.getInt(_kAutoBackupRetention) ?? 10;

  Future<void> setAutoBackupRetention(int value) =>
      _prefs.setInt(_kAutoBackupRetention, value);

  DateTime? get autoBackupLastAt =>
      DateTime.tryParse(_prefs.getString(_kAutoBackupLastAt) ?? '');

  Future<void> setAutoBackupLastAt(DateTime value) =>
      _prefs.setString(_kAutoBackupLastAt, value.toIso8601String());

  /// When an in-app reminder last fired, so a restart does not repeat it.
  DateTime? get reminderFiredAt =>
      DateTime.tryParse(_prefs.getString(_kReminderFiredAt) ?? '');

  Future<void> setReminderFiredAt(DateTime value) =>
      _prefs.setString(_kReminderFiredAt, value.toIso8601String());

  /// A PIN is configured (mirror of the secure-storage hash, so the lock can
  /// be shown on the very first frame instead of flashing the app).
  bool get appLockEnabled => _prefs.getBool(_kAppLockEnabled) ?? false;

  Future<void> setAppLockEnabled(bool value) =>
      _prefs.setBool(_kAppLockEnabled, value);

  /// Minutes of inactivity before locking (0 = only at launch).
  int get idleLockMinutes => _prefs.getInt(_kIdleLockMinutes) ?? 15;

  Future<void> setIdleLockMinutes(int value) =>
      _prefs.setInt(_kIdleLockMinutes, value);

  bool get billsGridView => _prefs.getBool(_kBillsGridView) ?? false;

  Future<void> setBillsGridView(bool value) =>
      _prefs.setBool(_kBillsGridView, value);

  bool get customersGridView => _prefs.getBool(_kCustomersGridView) ?? false;

  Future<void> setCustomersGridView(bool value) =>
      _prefs.setBool(_kCustomersGridView, value);

  /// Last desktop window geometry, or null on a first launch/corrupt value.
  WindowBounds? loadWindowBounds() {
    final raw = _prefs.getString(windowBoundsKey);
    if (raw == null) return null;
    try {
      return WindowBounds.fromJson(jsonDecode(raw));
    } on FormatException {
      return null;
    }
  }

  Future<void> saveWindowBounds(WindowBounds bounds) =>
      _prefs.setString(windowBoundsKey, jsonEncode(bounds.toJson()));

  /// Forgets remembered geometry so the next launch centres the window again.
  Future<void> clearWindowBounds() => _prefs.remove(windowBoundsKey);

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

  // Business profile fields for PDF headers (Q-04)
  static const _kBusinessAddress = 'business_address';
  static const _kBusinessPhone = 'business_phone';
  static const _kBusinessGSTIN = 'business_gstin';
  static const _kBusinessLogo = 'business_logo';

  String get businessAddress =>
      _prefs.getString(_kBusinessAddress) ?? 'PC-4, Namakkal, Tamil Nadu';

  Future<void> setBusinessAddress(String value) =>
      _prefs.setString(_kBusinessAddress, value);

  String get businessPhone => _prefs.getString(_kBusinessPhone) ?? '';

  Future<void> setBusinessPhone(String value) =>
      _prefs.setString(_kBusinessPhone, value);

  String get businessGSTIN => _prefs.getString(_kBusinessGSTIN) ?? '';

  Future<void> setBusinessGSTIN(String value) =>
      _prefs.setString(_kBusinessGSTIN, value);

  String? get businessLogo => _prefs.getString(_kBusinessLogo);

  Future<void> setBusinessLogo(String? value) async {
    if (value == null) {
      await _prefs.remove(_kBusinessLogo);
    } else {
      await _prefs.setString(_kBusinessLogo, value);
    }
  }

  // Reminder preferences (P15-04). Defaults mirror the Reminders screen.
  bool get reminderDue => _prefs.getBool('reminder_due') ?? true;
  bool get reminderFollowUps => _prefs.getBool('reminder_followups') ?? true;
  bool get reminderWeekly => _prefs.getBool('reminder_weekly') ?? true;
  bool get reminderBackup => _prefs.getBool('reminder_backup') ?? false;
  bool get reminderQuietHours => _prefs.getBool('reminder_quiet') ?? true;

  ReminderPreferences loadReminderPreferences() => ReminderPreferences(
    dueReminders: reminderDue,
    followUps: reminderFollowUps,
    weeklySummary: reminderWeekly,
    backupNudge: reminderBackup,
    quietHours: reminderQuietHours,
  );

  Future<void> saveReminderPreferences(ReminderPreferences prefs) =>
      Future.wait([
        _prefs.setBool('reminder_due', prefs.dueReminders),
        _prefs.setBool('reminder_followups', prefs.followUps),
        _prefs.setBool('reminder_weekly', prefs.weeklySummary),
        _prefs.setBool('reminder_backup', prefs.backupNudge),
        _prefs.setBool('reminder_quiet', prefs.quietHours),
      ]);

  static const defaultBusinessName =
      'The Professional Courier PC-4 Namakkal Trichy Road';

  String get businessName {
    final stored = _prefs.getString(_kBusinessName);
    // Upgrade the old factory default without touching any custom name the
    // owner may have saved in Business profile.
    if (stored == null || stored == 'PC-4 Courier Desk') {
      return defaultBusinessName;
    }
    return stored;
  }

  Future<void> setBusinessName(String value) =>
      _prefs.setString(_kBusinessName, value);
}

/// Reminder toggles from Settings → Reminders, persisted on-device.
class ReminderPreferences {
  const ReminderPreferences({
    this.dueReminders = true,
    this.followUps = true,
    this.weeklySummary = true,
    this.backupNudge = false,
    this.quietHours = true,
  });

  final bool dueReminders;
  final bool followUps;
  final bool weeklySummary;
  final bool backupNudge;
  final bool quietHours;

  ReminderPreferences copyWith({
    bool? dueReminders,
    bool? followUps,
    bool? weeklySummary,
    bool? backupNudge,
    bool? quietHours,
  }) => ReminderPreferences(
    dueReminders: dueReminders ?? this.dueReminders,
    followUps: followUps ?? this.followUps,
    weeklySummary: weeklySummary ?? this.weeklySummary,
    backupNudge: backupNudge ?? this.backupNudge,
    quietHours: quietHours ?? this.quietHours,
  );
}
