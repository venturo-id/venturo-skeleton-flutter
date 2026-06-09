import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Encrypted, OS-backed storage for SENSITIVE values only (auth tokens, etc.).
///
/// Backed by Keychain on iOS and EncryptedSharedPreferences (Keystore) on
/// Android — never use `get_storage`/SharedPreferences for secrets. Regular,
/// non-sensitive values (theme, flags) stay in [StorageService].
///
/// flutter_secure_storage is async, but the Dio auth interceptor needs a SYNC
/// token getter on every request. To bridge that gap we keep an in-memory
/// cache that is hydrated once via [init] (call it in bootstrap before runApp)
/// and kept in sync on every write/clear. Reads after init are therefore sync
/// and allocation-free.
///
/// Registered as a permanent [GetxService] in InitialBinding.
class SecureStorageService extends GetxService {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );

  static const _kAccess = 'secure_access_token';
  static const _kRefresh = 'secure_refresh_token';

  // Sync cache mirroring the encrypted store (see class doc for the why).
  String? _accessToken;
  String? _refreshToken;

  /// Hydrates the in-memory cache from secure storage. Must run before the
  /// first network call (i.e. before runApp). Never throws — a read failure
  /// just leaves the cache empty (treated as "logged out").
  Future<void> init() async {
    try {
      _accessToken = await _storage.read(key: _kAccess);
      _refreshToken = await _storage.read(key: _kRefresh);
    } catch (e, s) {
      AppLogger.e(
        'SecureStorage init failed',
        tag: 'SECURE',
        error: e,
        stackTrace: s,
      );
    }
  }

  String? get accessToken => _accessToken;
  String? get refreshToken => _refreshToken;
  bool get hasSession => (_accessToken ?? '').isNotEmpty;

  /// Persists tokens to the encrypted store and updates the sync cache. The
  /// cache is updated even if the disk write throws, so the current session
  /// keeps working for the lifetime of the process.
  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _accessToken = accessToken;
    _refreshToken = refreshToken;
    try {
      await _storage.write(key: _kAccess, value: accessToken);
      if (refreshToken != null) {
        await _storage.write(key: _kRefresh, value: refreshToken);
      } else {
        await _storage.delete(key: _kRefresh);
      }
    } catch (e, s) {
      AppLogger.e(
        'SecureStorage saveTokens failed',
        tag: 'SECURE',
        error: e,
        stackTrace: s,
      );
    }
  }

  /// Removes tokens from both the encrypted store and the sync cache.
  Future<void> clearTokens() async {
    _accessToken = null;
    _refreshToken = null;
    try {
      await _storage.delete(key: _kAccess);
      await _storage.delete(key: _kRefresh);
    } catch (e, s) {
      AppLogger.e(
        'SecureStorage clearTokens failed',
        tag: 'SECURE',
        error: e,
        stackTrace: s,
      );
    }
  }

  // ---- Generic helpers for other secrets (not cached) ----

  Future<String?> read(String key) async {
    try {
      return await _storage.read(key: key);
    } catch (e, s) {
      AppLogger.e(
        'SecureStorage read failed for "$key"',
        tag: 'SECURE',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  Future<void> write(String key, String value) async {
    try {
      await _storage.write(key: key, value: value);
    } catch (e, s) {
      AppLogger.e(
        'SecureStorage write failed for "$key"',
        tag: 'SECURE',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> delete(String key) async {
    try {
      await _storage.delete(key: key);
    } catch (e, s) {
      AppLogger.e(
        'SecureStorage delete failed for "$key"',
        tag: 'SECURE',
        error: e,
        stackTrace: s,
      );
    }
  }
}
