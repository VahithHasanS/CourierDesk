import 'package:flutter/foundation.dart';

/// The operating-system family the app is running on.
///
/// Kept as an enum (rather than raw `TargetPlatform`) so web and unknown
/// targets are first-class and no shared file needs `dart:io`.
enum PlatformFamily { android, ios, linux, windows, macOS, web, unknown }

/// What the current platform can do natively.
///
/// These are *platform* capabilities, not device facts: a Linux machine may run
/// without a keyring, and an Android phone may have no fingerprint reader. Ports
/// check the runtime condition and the UI explains it; this class only answers
/// "does the platform expose this API at all?".
///
/// This is the single place that encodes platform differences. Everything else
/// asks a capability question instead of branching on an OS name.
@immutable
class AppPlatform {
  const AppPlatform({
    required this.family,
    required this.label,
    required this.supportsWindowManagement,
    required this.supportsNativeNotifications,
    required this.supportsScheduledNotifications,
    required this.supportsFileShare,
    required this.supportsTextShare,
    required this.supportsBiometricUnlock,
    required this.supportsSecureStorage,
  });

  /// Android phone/tablet.
  static const android = AppPlatform(
    family: PlatformFamily.android,
    label: 'Android',
    supportsWindowManagement: false,
    supportsNativeNotifications: true,
    supportsScheduledNotifications: true,
    supportsFileShare: true,
    supportsTextShare: true,
    supportsBiometricUnlock: true,
    supportsSecureStorage: true,
  );

  /// iPhone/iPad.
  static const ios = AppPlatform(
    family: PlatformFamily.ios,
    label: 'iOS',
    supportsWindowManagement: false,
    supportsNativeNotifications: true,
    supportsScheduledNotifications: true,
    supportsFileShare: true,
    supportsTextShare: true,
    supportsBiometricUnlock: true,
    supportsSecureStorage: true,
  );

  /// Linux desktop.
  ///
  /// `flutter_local_notifications_linux` 9.x exposes `show`/`cancel` only, so
  /// reminder scheduling needs an in-app scheduler that fires while the app is
  /// open. `share_plus` throws for files on Linux, so documents are saved with a
  /// file dialog and revealed in the file manager instead.
  static const linux = AppPlatform(
    family: PlatformFamily.linux,
    label: 'Linux',
    supportsWindowManagement: true,
    supportsNativeNotifications: true,
    supportsScheduledNotifications: false,
    supportsFileShare: false,
    supportsTextShare: true,
    supportsBiometricUnlock: false,
    supportsSecureStorage: true,
  );

  /// Windows desktop.
  static const windows = AppPlatform(
    family: PlatformFamily.windows,
    label: 'Windows',
    supportsWindowManagement: true,
    supportsNativeNotifications: true,
    supportsScheduledNotifications: true,
    supportsFileShare: true,
    supportsTextShare: true,
    supportsBiometricUnlock: true,
    supportsSecureStorage: true,
  );

  /// macOS desktop (enabled later; capabilities recorded now).
  static const macOS = AppPlatform(
    family: PlatformFamily.macOS,
    label: 'macOS',
    supportsWindowManagement: true,
    supportsNativeNotifications: true,
    supportsScheduledNotifications: true,
    supportsFileShare: true,
    supportsTextShare: true,
    supportsBiometricUnlock: true,
    supportsSecureStorage: true,
  );

  /// Browser preview: local data only, no native capabilities.
  static const web = AppPlatform(
    family: PlatformFamily.web,
    label: 'Web',
    supportsWindowManagement: false,
    supportsNativeNotifications: false,
    supportsScheduledNotifications: false,
    supportsFileShare: false,
    supportsTextShare: false,
    supportsBiometricUnlock: false,
    supportsSecureStorage: false,
  );

  /// Anything the app was not built for.
  static const unknown = AppPlatform(
    family: PlatformFamily.unknown,
    label: 'Unknown',
    supportsWindowManagement: false,
    supportsNativeNotifications: false,
    supportsScheduledNotifications: false,
    supportsFileShare: false,
    supportsTextShare: false,
    supportsBiometricUnlock: false,
    supportsSecureStorage: false,
  );

  /// Resolves capabilities for a Flutter target platform.
  ///
  /// Pass `isWeb: true` on web, where `defaultTargetPlatform` reports the host
  /// OS rather than the browser.
  factory AppPlatform.forTarget(TargetPlatform? target, {bool isWeb = false}) {
    if (isWeb) return web;
    return switch (target) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      TargetPlatform.linux => linux,
      TargetPlatform.windows => windows,
      TargetPlatform.macOS => macOS,
      TargetPlatform.fuchsia => unknown,
      null => unknown,
    };
  }

  /// Capabilities of the platform this build is running on.
  static AppPlatform get current =>
      AppPlatform.forTarget(defaultTargetPlatform, isWeb: kIsWeb);

  final PlatformFamily family;

  /// Human-readable name for diagnostics and settings rows.
  final String label;

  /// Window size/position API (minimum size, remembered geometry).
  final bool supportsWindowManagement;

  /// Some native notification surface exists.
  final bool supportsNativeNotifications;

  /// Notifications can fire while the app is closed (OS scheduler).
  final bool supportsScheduledNotifications;

  /// A share sheet that accepts file attachments.
  final bool supportsFileShare;

  /// A share sheet (or mail fallback) that accepts text.
  final bool supportsTextShare;

  /// The platform offers a biometric/Hello unlock API.
  ///
  /// Whether it is enrolled and usable is a runtime check in the lock port.
  final bool supportsBiometricUnlock;

  /// Secure credential storage exists (Keystore, DPAPI, libsecret).
  final bool supportsSecureStorage;

  bool get isDesktop =>
      family == PlatformFamily.linux ||
      family == PlatformFamily.windows ||
      family == PlatformFamily.macOS;

  bool get isMobile =>
      family == PlatformFamily.android || family == PlatformFamily.ios;

  bool get isLinux => family == PlatformFamily.linux;

  bool get isWindows => family == PlatformFamily.windows;

  /// True when reminders must be fired by the app itself because the OS cannot
  /// schedule them (Linux desktop).
  bool get needsInAppReminders =>
      supportsNativeNotifications && !supportsScheduledNotifications;

  @override
  bool operator ==(Object other) =>
      other is AppPlatform && other.family == family;

  @override
  int get hashCode => family.hashCode;

  @override
  String toString() => 'AppPlatform($label)';
}
