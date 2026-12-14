// The constructor uses public parameter names (storage, platform, …) that map
// to private fields, so the initializing-formals rewrite does not apply.
// ignore_for_file: prefer_initializing_formals

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:local_auth/local_auth.dart';

import '../platform/app_platform.dart';
import '../platform/lock_service.dart';
import '../platform/secure_storage_port.dart';

/// PBKDF2-HMAC-SHA256 of [pin] with [salt] (base64 output).
///
/// Pure so it can be tested and tuned; the default iteration count is chosen
/// for a 4–6 digit PIN on a phone-class CPU.
String hashPin(
  String pin,
  String salt, {
  int iterations = defaultPinIterations,
  int length = 32,
}) {
  const hashLength = 32;
  final hmac = Hmac(sha256, utf8.encode(pin));
  final saltBytes = base64Decode(salt);
  final blocks = (length / hashLength).ceil();
  final out = BytesBuilder(copy: false);
  for (var block = 1; block <= blocks; block++) {
    final first = Uint8List.fromList([
      ...saltBytes,
      (block >> 24) & 0xff,
      (block >> 16) & 0xff,
      (block >> 8) & 0xff,
      block & 0xff,
    ]);
    var u = hmac.convert(first).bytes;
    final acc = Uint8List.fromList(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < acc.length; j++) {
        acc[j] ^= u[j];
      }
    }
    out.add(acc);
  }
  return base64Encode(out.takeBytes().sublist(0, length));
}

/// Iterations used in the app. Tests pass a small number to stay fast.
const defaultPinIterations = 120000;

/// Compares two secrets without leaking where they differ.
bool constantTimeEquals(String a, String b) {
  final left = utf8.encode(a);
  final right = utf8.encode(b);
  if (left.length != right.length) return false;
  var diff = 0;
  for (var i = 0; i < left.length; i++) {
    diff |= left[i] ^ right[i];
  }
  return diff == 0;
}

/// Wait time after [failedAttempts] wrong PINs: none for the first two, then
/// 5 s doubling up to 5 minutes.
Duration pinBackoff(int failedAttempts) {
  if (failedAttempts < 2) return Duration.zero;
  final seconds = 5 * pow(2, failedAttempts - 2).toInt();
  return Duration(seconds: seconds.clamp(0, 300));
}

/// A 16-byte random salt, base64 encoded.
String newPinSalt([Random? random]) {
  final source = random ?? Random.secure();
  final bytes = Uint8List.fromList(
    List<int>.generate(16, (_) => source.nextInt(256)),
  );
  return base64Encode(bytes);
}

/// PIN lock (and Windows Hello where the platform has it), stored in the
/// platform's secure storage with an honest capability answer.
///
/// The PIN itself is never stored: only a salted PBKDF2 hash. Failed attempts
/// and their backoff live next to it so a restart cannot skip the wait.
class PinLockService implements LockService {
  PinLockService({
    required SecureStoragePort storage,
    required AppPlatform platform,
    LocalAuthentication? biometrics,
    int iterations = defaultPinIterations,
    DateTime Function()? clock,
    Random? random,
  }) : _storage = storage,
       _platform = platform,
       _biometrics = biometrics,
       _iterations = iterations,
       _clock = clock ?? DateTime.now,
       _random = random;

  static const _pinHashKey = 'app_lock.pin_hash';
  static const _pinSaltKey = 'app_lock.pin_salt';
  static const _biometricsKey = 'app_lock.biometrics';
  static const _attemptsKey = 'app_lock.attempts';
  static const _blockedUntilKey = 'app_lock.blocked_until';

  final SecureStoragePort _storage;
  final AppPlatform _platform;
  final LocalAuthentication? _biometrics;
  final int _iterations;
  final DateTime Function() _clock;
  final Random? _random;

  bool _locked = false;

  @override
  LockCapability get capability => _platform.supportsBiometricUnlock
      ? LockCapability.pinAndBiometrics
      : LockCapability.pin;

  @override
  Future<LockStatus> status() async {
    final configured = await _storage.read(_pinHashKey) != null;
    return LockStatus(
      capability: capability,
      configured: configured,
      locked: configured && _locked,
    );
  }

  /// Locks now (called at launch and on idle).
  @override
  Future<void> lock() async {
    _locked = true;
  }

  @override
  Future<void> setPin(String pin) async {
    if (pin.length < 4) {
      throw ArgumentError.value(pin.length, 'pin', 'At least 4 digits');
    }
    final salt = newPinSalt(_random);
    await _storage.write(_pinSaltKey, salt);
    await _storage.write(
      _pinHashKey,
      hashPin(pin, salt, iterations: _iterations),
    );
    await _storage.delete(_attemptsKey);
    await _storage.delete(_blockedUntilKey);
    _locked = false;
  }

  /// Remaining wait after too many wrong PINs (zero when free).
  Future<Duration> remainingBackoff() async {
    final raw = await _storage.read(_blockedUntilKey);
    final until = raw == null ? null : DateTime.tryParse(raw);
    if (until == null) return Duration.zero;
    final left = until.difference(_clock());
    return left.isNegative ? Duration.zero : left;
  }

  @override
  Future<bool> verifyPin(String pin) async {
    if (await remainingBackoff() > Duration.zero) return false;
    final salt = await _storage.read(_pinSaltKey);
    final hash = await _storage.read(_pinHashKey);
    if (salt == null || hash == null) return false;

    final candidate = hashPin(pin, salt, iterations: _iterations);
    if (constantTimeEquals(candidate, hash)) {
      await _storage.delete(_attemptsKey);
      await _storage.delete(_blockedUntilKey);
      _locked = false;
      return true;
    }

    final attempts =
        (int.tryParse(await _storage.read(_attemptsKey) ?? '') ?? 0) + 1;
    await _storage.write(_attemptsKey, '$attempts');
    final backoff = pinBackoff(attempts);
    if (backoff > Duration.zero) {
      await _storage.write(
        _blockedUntilKey,
        _clock().add(backoff).toIso8601String(),
      );
    }
    return false;
  }

  @override
  Future<bool> unlockWithBiometrics() async {
    if (!_platform.supportsBiometricUnlock) return false;
    final enabled = await _storage.read(_biometricsKey) == 'true';
    final auth = _biometrics;
    if (!enabled || auth == null) return false;
    try {
      final ok = await auth.authenticate(localizedReason: 'Unlock CourierDesk');
      if (ok) _locked = false;
      return ok;
    } on Object {
      return false;
    }
  }

  /// Enables or disables the biometric unlock where the platform has it.
  Future<void> setBiometricsEnabled(bool value) async {
    if (!_platform.supportsBiometricUnlock) return;
    await _storage.write(_biometricsKey, '$value');
  }

  Future<bool> biometricsEnabled() async =>
      _platform.supportsBiometricUnlock &&
      await _storage.read(_biometricsKey) == 'true';

  @override
  Future<void> clear() async {
    await _storage.delete(_pinHashKey);
    await _storage.delete(_pinSaltKey);
    await _storage.delete(_biometricsKey);
    await _storage.delete(_attemptsKey);
    await _storage.delete(_blockedUntilKey);
    _locked = false;
  }
}
