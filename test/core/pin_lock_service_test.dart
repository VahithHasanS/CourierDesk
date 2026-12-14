import 'package:courierdesk/core/platform/app_platform.dart';
import 'package:courierdesk/core/platform/lock_service.dart';
import 'package:courierdesk/core/platform/secure_storage_port.dart';
import 'package:courierdesk/core/security/pin_lock_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// The PIN is never stored, wrong tries cost time, and the lock cannot be
/// skipped by restarting (the backoff is persisted with the hash).
void main() {
  test('the hash is deterministic per salt and changes with it', () {
    const saltA = 'c2FsdC1hLTE2LWJ5dGVzIQ=='; // any valid base64
    const saltB = 'c2FsdC1iLTE2LWJ5dGVzIQ==';
    final a = hashPin('1234', saltA, iterations: 50);
    expect(hashPin('1234', saltA, iterations: 50), a);
    expect(hashPin('1234', saltB, iterations: 50), isNot(a));
    expect(hashPin('1235', saltA, iterations: 50), isNot(a));
    expect(hashPin('1234', saltA, iterations: 51), isNot(a));
  });

  test('constant-time equality', () {
    expect(constantTimeEquals('abc', 'abc'), isTrue);
    expect(constantTimeEquals('abc', 'abd'), isFalse);
    expect(constantTimeEquals('abc', 'ab'), isFalse);
  });

  test('backoff grows and is capped', () {
    expect(pinBackoff(0), Duration.zero);
    expect(pinBackoff(1), Duration.zero);
    expect(pinBackoff(2), const Duration(seconds: 5));
    expect(pinBackoff(3), const Duration(seconds: 10));
    expect(pinBackoff(4), const Duration(seconds: 20));
    expect(pinBackoff(20), const Duration(minutes: 5));
  });

  group('service', () {
    late MemorySecureStoragePort storage;
    late DateTime now;
    late PinLockService service;

    setUp(() {
      storage = MemorySecureStoragePort();
      now = DateTime(2026, 12, 14, 12);
      service = PinLockService(
        storage: storage,
        platform: AppPlatform.linux,
        iterations: 30,
        clock: () => now,
      );
    });

    test('a PIN can be set, locked and verified', () async {
      expect((await service.status()).configured, isFalse);
      await service.setPin('1234');
      var status = await service.status();
      expect(status.configured, isTrue);
      expect(status.locked, isFalse);

      await service.lock();
      expect((await service.status()).locked, isTrue);

      expect(await service.verifyPin('1234'), isTrue);
      expect((await service.status()).locked, isFalse);
    });

    test('wrong PINs apply the persisted backoff', () async {
      await service.setPin('1234');
      await service.lock();

      expect(await service.verifyPin('0000'), isFalse);
      expect(await service.verifyPin('0000'), isFalse);
      expect(await service.remainingBackoff(), const Duration(seconds: 5));
      // Even the right PIN waits.
      expect(await service.verifyPin('1234'), isFalse);

      now = now.add(const Duration(seconds: 6));
      expect(await service.verifyPin('1234'), isTrue);
      expect(await service.remainingBackoff(), Duration.zero);
    });

    test('the backoff survives a restart', () async {
      await service.setPin('1234');
      await service.verifyPin('0000');
      await service.verifyPin('0000');

      final restarted = PinLockService(
        storage: storage,
        platform: AppPlatform.linux,
        iterations: 30,
        clock: () => now,
      );
      expect(await restarted.remainingBackoff(), const Duration(seconds: 5));
    });

    test('capability follows the platform', () {
      expect(service.capability, LockCapability.pin);
      final windows = PinLockService(
        storage: storage,
        platform: AppPlatform.windows,
      );
      expect(windows.capability, LockCapability.pinAndBiometrics);
    });

    test('biometrics are refused where the platform has none', () async {
      await service.setPin('1234');
      expect(await service.unlockWithBiometrics(), isFalse);
    });

    test('too-short PINs are rejected and clear removes everything', () async {
      expect(() => service.setPin('123'), throwsArgumentError);
      await service.setPin('1234');
      await service.clear();
      final status = await service.status();
      expect(status.configured, isFalse);
      expect(await storage.read('app_lock.pin_hash'), isNull);
    });
  });
}
