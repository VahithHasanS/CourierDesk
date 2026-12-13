import 'package:courierdesk/core/platform/app_platform.dart';
import 'package:courierdesk/core/platform/file_save_service.dart';
import 'package:courierdesk/core/platform/lock_service.dart';
import 'package:courierdesk/core/platform/notifications_port.dart';
import 'package:courierdesk/core/platform/secure_storage_port.dart';
import 'package:courierdesk/core/platform/share_service.dart';
import 'package:courierdesk/core/sync/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

/// The ports must answer capability questions correctly and never throw at the
/// caller, because a missing OS feature is a normal state, not an error.
void main() {
  group('ShareService', () {
    test('Linux reports files as unsupported without touching the plugin', () {
      const service = PlatformShareService(platform: AppPlatform.linux);
      expect(service.canShareFiles, isFalse);
      expect(service.canShareText, isTrue);
    });

    test(
      'file sharing on Linux returns unsupported instead of throwing',
      () async {
        const service = PlatformShareService(platform: AppPlatform.linux);
        expect(
          await service.shareFile(path: '/tmp/bill.pdf'),
          ShareOutcome.unsupported,
        );
      },
    );

    test('web cannot share text', () async {
      const service = PlatformShareService(platform: AppPlatform.web);
      expect(service.canShareText, isFalse);
      expect(await service.shareText(text: 'hello'), ShareOutcome.unsupported);
    });

    test('empty text is not shared', () async {
      const service = PlatformShareService(platform: AppPlatform.android);
      expect(await service.shareText(text: '   '), ShareOutcome.unsupported);
    });

    test('Windows advertises file sharing', () {
      const service = PlatformShareService(platform: AppPlatform.windows);
      expect(service.canShareFiles, isTrue);
      expect(service.canShareText, isTrue);
    });

    test('a plugin failure is reported, never thrown', () async {
      // No share plugin is registered in the test binding, which is exactly the
      // "missing platform implementation" case the port exists to absorb.
      const service = PlatformShareService(platform: AppPlatform.android);
      expect(await service.shareText(text: 'hello'), ShareOutcome.failed);
    });
  });

  group('FileSaveService', () {
    test('web cannot save or reveal', () async {
      const service = PlatformFileSaveService(platform: AppPlatform.web);
      expect(service.canSaveFile, isFalse);
      expect(service.canRevealInFolder, isFalse);
      final result = await service.saveBytes(
        suggestedFileName: 'backup.json',
        bytes: const [1, 2, 3],
      );
      expect(result.saved, isFalse);
      expect(result.location, isNull);
      expect(await service.revealInFolder('/tmp'), isFalse);
    });

    test('desktop can save and reveal, mobile can only save', () {
      expect(
        const PlatformFileSaveService(platform: AppPlatform.linux)
            .canRevealInFolder,
        isTrue,
      );
      expect(
        const PlatformFileSaveService(platform: AppPlatform.windows)
            .canSaveFile,
        isTrue,
      );
      expect(
        const PlatformFileSaveService(platform: AppPlatform.android)
            .canRevealInFolder,
        isFalse,
      );
    });
  });

  group('NotificationsPort', () {
    test('Linux schedules in-app because the plugin cannot', () async {
      const port = NativeNotificationsPort(platform: AppPlatform.linux);
      expect(port.canScheduleNatively, isFalse);
      expect(port.needsInAppScheduler, isTrue);
      // Must complete without reaching zonedSchedule (unimplemented on Linux).
      await port.replaceSchedule(const []);
    });

    test('Windows schedules natively', () {
      const port = NativeNotificationsPort(platform: AppPlatform.windows);
      expect(port.canScheduleNatively, isTrue);
      expect(port.needsInAppScheduler, isFalse);
    });

    test('Android schedules natively', () {
      const port = NativeNotificationsPort(platform: AppPlatform.android);
      expect(port.canScheduleNatively, isTrue);
      expect(port.needsInAppScheduler, isFalse);
    });

    test('disabled port answers no to everything', () async {
      const port = DisabledNotificationsPort();
      expect(port.canScheduleNatively, isFalse);
      expect(port.needsInAppScheduler, isFalse);
      await port.initialise();
      expect(await port.requestPermission(), isFalse);
      expect(await port.areEnabled(), isFalse);
      await port.replaceSchedule(const []);
    });
  });

  group('SecureStoragePort', () {
    test('probes a working store and cleans up its probe key', () async {
      final store = MemoryTokenStore();
      final port = KeyringStoragePort(store, platform: AppPlatform.linux);
      expect(port.platformSupportsSecureStorage, isTrue);
      expect(await port.probe(), isTrue);
      expect(store.values, isEmpty);
    });

    test('a missing keyring fails the probe instead of throwing', () async {
      final port = KeyringStoragePort(
        _ThrowingTokenStore(),
        platform: AppPlatform.linux,
      );
      expect(await port.probe(), isFalse);
    });

    test('does not probe a platform without secure storage', () async {
      final port = KeyringStoragePort(
        _ThrowingTokenStore(),
        platform: AppPlatform.web,
      );
      expect(port.platformSupportsSecureStorage, isFalse);
      expect(await port.probe(), isFalse);
    });

    test('memory fallback is honest about not being secure', () async {
      final port = MemorySecureStoragePort();
      expect(port.platformSupportsSecureStorage, isFalse);
      expect(await port.probe(), isFalse);
      await port.write('k', 'v');
      expect(await port.read('k'), 'v');
      await port.clear();
      expect(await port.read('k'), isNull);
    });
  });

  group('LockService', () {
    test('unsupported lock reports no capability', () async {
      const service = UnsupportedLockService();
      expect(service.capability, LockCapability.none);
      final status = await service.status();
      expect(status.canLock, isFalse);
      expect(status.configured, isFalse);
      expect(status.locked, isFalse);
      expect(await service.verifyPin('1234'), isFalse);
      expect(await service.unlockWithBiometrics(), isFalse);
    });
  });
}

class _ThrowingTokenStore implements TokenStore {
  @override
  Future<String?> read(String key) async => throw StateError('no keyring');

  @override
  Future<void> write(String key, String value) async =>
      throw StateError('no keyring');

  @override
  Future<void> delete(String key) async => throw StateError('no keyring');

  @override
  Future<void> clear() async => throw StateError('no keyring');
}
