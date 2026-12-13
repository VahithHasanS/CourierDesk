import 'package:courierdesk/core/platform/app_platform.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Platform capabilities drive every desktop branch (window management, file
/// sharing, reminder scheduling), so the matrix is pinned here deliberately.
void main() {
  group('forTarget', () {
    test('maps Flutter targets to families', () {
      expect(
        AppPlatform.forTarget(TargetPlatform.android).family,
        PlatformFamily.android,
      );
      expect(
        AppPlatform.forTarget(TargetPlatform.iOS).family,
        PlatformFamily.ios,
      );
      expect(
        AppPlatform.forTarget(TargetPlatform.linux).family,
        PlatformFamily.linux,
      );
      expect(
        AppPlatform.forTarget(TargetPlatform.windows).family,
        PlatformFamily.windows,
      );
      expect(
        AppPlatform.forTarget(TargetPlatform.macOS).family,
        PlatformFamily.macOS,
      );
      expect(
        AppPlatform.forTarget(TargetPlatform.fuchsia).family,
        PlatformFamily.unknown,
      );
      expect(AppPlatform.forTarget(null).family, PlatformFamily.unknown);
    });

    test('web wins over the host platform', () {
      // Chrome on this Linux machine reports linux; the browser is still web.
      final platform = AppPlatform.forTarget(TargetPlatform.linux, isWeb: true);
      expect(platform.family, PlatformFamily.web);
      expect(platform.isDesktop, isFalse);
      expect(platform.supportsNativeNotifications, isFalse);
    });
  });

  group('desktop capability matrix', () {
    test('Linux cannot schedule notifications or share files', () {
      const linux = AppPlatform.linux;
      expect(linux.isDesktop, isTrue);
      expect(linux.isMobile, isFalse);
      expect(linux.supportsWindowManagement, isTrue);
      expect(linux.supportsNativeNotifications, isTrue);
      expect(linux.supportsScheduledNotifications, isFalse);
      expect(linux.supportsFileShare, isFalse);
      expect(linux.supportsTextShare, isTrue);
      expect(linux.supportsBiometricUnlock, isFalse);
      expect(linux.supportsSecureStorage, isTrue);
      expect(linux.needsInAppReminders, isTrue);
    });

    test('Windows is fully capable', () {
      const windows = AppPlatform.windows;
      expect(windows.isDesktop, isTrue);
      expect(windows.supportsWindowManagement, isTrue);
      expect(windows.supportsNativeNotifications, isTrue);
      expect(windows.supportsScheduledNotifications, isTrue);
      expect(windows.supportsFileShare, isTrue);
      expect(windows.supportsBiometricUnlock, isTrue);
      expect(windows.needsInAppReminders, isFalse);
    });

    test('macOS mirrors Windows capability-wise', () {
      const macOS = AppPlatform.macOS;
      expect(macOS.isDesktop, isTrue);
      expect(macOS.supportsScheduledNotifications, isTrue);
      expect(macOS.supportsFileShare, isTrue);
    });
  });

  group('mobile capability matrix', () {
    test('Android schedules natively and has no window management', () {
      const android = AppPlatform.android;
      expect(android.isMobile, isTrue);
      expect(android.isDesktop, isFalse);
      expect(android.supportsWindowManagement, isFalse);
      expect(android.supportsScheduledNotifications, isTrue);
      expect(android.supportsFileShare, isTrue);
      expect(android.supportsSecureStorage, isTrue);
      expect(android.needsInAppReminders, isFalse);
    });

    test('iOS mirrors Android for the flags the app uses', () {
      const ios = AppPlatform.ios;
      expect(ios.isMobile, isTrue);
      expect(ios.supportsScheduledNotifications, isTrue);
      expect(ios.supportsFileShare, isTrue);
    });
  });

  test('web and unknown expose no native capability', () {
    for (final platform in [AppPlatform.web, AppPlatform.unknown]) {
      expect(platform.supportsWindowManagement, isFalse);
      expect(platform.supportsNativeNotifications, isFalse);
      expect(platform.supportsScheduledNotifications, isFalse);
      expect(platform.supportsFileShare, isFalse);
      expect(platform.supportsTextShare, isFalse);
      expect(platform.supportsBiometricUnlock, isFalse);
      expect(platform.supportsSecureStorage, isFalse);
      expect(platform.needsInAppReminders, isFalse);
    }
  });

  test('current resolves to a known family in tests', () {
    // flutter_test reports the host platform (linux here, macOS in CI).
    expect(AppPlatform.current.family, isNot(PlatformFamily.unknown));
    expect(AppPlatform.current.family, isNot(PlatformFamily.web));
  });

  test('equality is by family and label is stable', () {
    expect(AppPlatform.linux, AppPlatform.forTarget(TargetPlatform.linux));
    expect(AppPlatform.linux, isNot(AppPlatform.windows));
    expect(AppPlatform.linux.label, 'Linux');
    expect(AppPlatform.linux.toString(), 'AppPlatform(Linux)');
  });
}
