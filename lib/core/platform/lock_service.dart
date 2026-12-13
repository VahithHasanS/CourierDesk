import 'package:flutter/foundation.dart';

/// What kind of app lock the current device can offer.
enum LockCapability {
  /// No lock available (web, unsupported platform).
  none,

  /// PIN only (Linux desktop and any device without enrolled biometrics).
  pin,

  /// PIN plus a biometric/Hello unlock.
  pinAndBiometrics,
}

/// Current lock state.
@immutable
class LockStatus {
  const LockStatus({
    required this.capability,
    required this.configured,
    required this.locked,
  });

  const LockStatus.unavailable()
    : capability = LockCapability.none,
      configured = false,
      locked = false;

  final LockCapability capability;

  /// A PIN has been set up.
  final bool configured;

  /// The app is currently locked and must be unlocked before use.
  final bool locked;

  bool get canLock => capability != LockCapability.none;

  bool get canUseBiometrics => capability == LockCapability.pinAndBiometrics;

  @override
  bool operator ==(Object other) =>
      other is LockStatus &&
      other.capability == capability &&
      other.configured == configured &&
      other.locked == locked;

  @override
  int get hashCode => Object.hash(capability, configured, locked);
}

/// App-lock contract.
///
/// Implemented in D4 with a PBKDF2-hashed PIN, failed-attempt backoff, idle
/// auto-lock and optional Windows Hello. Nothing here touches shares, tokens or
/// the ledger; the lock only gates the UI.
abstract interface class LockService {
  LockCapability get capability;

  Future<LockStatus> status();

  /// Stores a new PIN (hashed, never plain) and unlocks.
  Future<void> setPin(String pin);

  /// Verifies a PIN, applying the backoff policy on failure.
  Future<bool> verifyPin(String pin);

  /// Biometric/Hello unlock. False when unavailable or not recognised.
  Future<bool> unlockWithBiometrics();

  /// Locks immediately (also used by the idle timer).
  Future<void> lock();

  /// Removes the PIN and biometric enrolment.
  Future<void> clear();
}

/// Used on web, in tests, and wherever the lock is not implemented yet.
class UnsupportedLockService implements LockService {
  const UnsupportedLockService();

  @override
  LockCapability get capability => LockCapability.none;

  @override
  Future<LockStatus> status() async => const LockStatus.unavailable();

  @override
  Future<void> setPin(String pin) async {}

  @override
  Future<bool> verifyPin(String pin) async => false;

  @override
  Future<bool> unlockWithBiometrics() async => false;

  @override
  Future<void> lock() async {}

  @override
  Future<void> clear() async {}
}
