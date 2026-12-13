import '../sync/token_store.dart';
import 'app_platform.dart';

/// Secure credential storage with a runtime availability answer.
///
/// Tokens must never land in SharedPreferences or the Drift database. Android
/// uses the Keystore, Windows DPAPI; Linux needs a running keyring (libsecret).
/// When the keyring is missing, [probe] returns false and the caller falls back
/// to [MemorySecureStoragePort] for the session — visibly, never silently.
abstract interface class SecureStoragePort {
  /// The platform exposes a secure store at all.
  bool get platformSupportsSecureStorage;

  /// Writes and reads a throwaway value to prove the store works right now.
  Future<bool> probe();

  Future<String?> read(String key);

  Future<void> write(String key, String value);

  Future<void> delete(String key);

  Future<void> clear();
}

/// Wraps an existing [TokenStore] (Keystore/DPAPI/libsecret) with a probe.
class KeyringStoragePort implements SecureStoragePort {
  KeyringStoragePort(this._store, {this.platform});

  final TokenStore _store;

  /// Injectable for tests; defaults to [AppPlatform.current].
  final AppPlatform? platform;

  static const _probeKey = 'courierdesk.secure_storage.probe';

  AppPlatform get _platform => platform ?? AppPlatform.current;

  @override
  bool get platformSupportsSecureStorage => _platform.supportsSecureStorage;

  @override
  Future<bool> probe() async {
    if (!platformSupportsSecureStorage) return false;
    try {
      await _store.write(_probeKey, DateTime.now().toIso8601String());
      final readBack = await _store.read(_probeKey);
      await _store.delete(_probeKey);
      return readBack != null;
    } on Object {
      return false;
    }
  }

  @override
  Future<String?> read(String key) => _store.read(key);

  @override
  Future<void> write(String key, String value) => _store.write(key, value);

  @override
  Future<void> delete(String key) => _store.delete(key);

  @override
  Future<void> clear() => _store.clear();
}

/// Session-only fallback: never claims to be secure, loses data on exit.
class MemorySecureStoragePort implements SecureStoragePort {
  MemorySecureStoragePort();

  final MemoryTokenStore _store = MemoryTokenStore();

  @override
  bool get platformSupportsSecureStorage => false;

  @override
  Future<bool> probe() async => false;

  @override
  Future<String?> read(String key) => _store.read(key);

  @override
  Future<void> write(String key, String value) => _store.write(key, value);

  @override
  Future<void> delete(String key) => _store.delete(key);

  @override
  Future<void> clear() => _store.clear();
}
