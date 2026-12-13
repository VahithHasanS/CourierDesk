import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../sync/token_store.dart';
import 'app_platform.dart';
import 'file_save_service.dart';
import 'lock_service.dart';
import 'notifications_port.dart';
import 'secure_storage_port.dart';
import 'share_service.dart';
import 'window_service.dart';

/// Capabilities of the platform this build is running on.
///
/// Overridden in widget tests to pin a target platform.
final appPlatformProvider = Provider<AppPlatform>((ref) => AppPlatform.current);

/// Window geometry. The desktop implementation is installed in D1.2; until then
/// the no-op service keeps web, mobile and tests working unchanged.
final windowServiceProvider = Provider<WindowService>(
  (ref) => const NoopWindowService(),
);

/// Text/file sharing with a capability answer up front.
final shareServiceProvider = Provider<ShareService>(
  (ref) => PlatformShareService(platform: ref.watch(appPlatformProvider)),
);

/// Save dialogs and "open data folder".
final fileSaveServiceProvider = Provider<FileSaveService>(
  (ref) => PlatformFileSaveService(platform: ref.watch(appPlatformProvider)),
);

/// Reminder delivery: OS scheduling where available, in-app on Linux.
final notificationsPortProvider = Provider<NotificationsPort>((ref) {
  final platform = ref.watch(appPlatformProvider);
  return platform.supportsNativeNotifications
      ? NativeNotificationsPort(platform: platform)
      : const DisabledNotificationsPort();
});

/// Secure credential storage (keyring/DPAPI/Keystore) with a runtime probe.
final secureStoragePortProvider = Provider<SecureStoragePort>(
  (ref) => KeyringStoragePort(
    SecureTokenStore(),
    platform: ref.watch(appPlatformProvider),
  ),
);

/// App lock. Real PIN/biometric handling lands in D4.
final lockServiceProvider = Provider<LockService>(
  (ref) => const UnsupportedLockService(),
);
