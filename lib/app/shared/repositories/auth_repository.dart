import 'package:venturo_skeleton/app/core/config/app_config.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';
import 'package:venturo_skeleton/app/shared/mock/mock_data.dart';
import 'package:venturo_skeleton/app/shared/models/user_model.dart';
import 'package:venturo_skeleton/app/shared/providers/auth_provider.dart';
import 'package:venturo_skeleton/app/shared/repositories/base_repository.dart';
import 'package:venturo_skeleton/app/shared/services/secure_storage_service.dart';
import 'package:venturo_skeleton/app/shared/services/storage_service.dart';

/// Business-facing data API for authentication. Controllers depend on THIS,
/// never on AuthProvider or Dio directly. Handles the mock toggle, error
/// mapping (via [guard]), and session persistence:
///   - auth tokens  → [SecureStorageService] (encrypted, Keychain/Keystore)
///   - user profile → [StorageService] (non-sensitive cache)
class AuthRepository extends BaseRepository {
  final AuthProvider _provider;
  final StorageService _storage;
  final SecureStorageService _secureStorage;
  final AppConfig _config;

  AuthRepository({
    required AuthProvider provider,
    required StorageService storage,
    required SecureStorageService secureStorage,
    required AppConfig config,
  }) : _provider = provider,
       _storage = storage,
       _secureStorage = secureStorage,
       _config = config;

  bool get isLoggedIn => _secureStorage.hasSession;
  UserModel? get cachedUser => _storage.user;

  Future<ApiResult<UserModel>> login({
    required String username,
    required String password,
  }) {
    return guard(() async {
      if (_config.useMock) {
        await Future<void>.delayed(_config.mockLatency);
        const user = MockData.user;
        await _secureStorage.saveTokens(
          accessToken: 'mock-access-token',
          refreshToken: 'mock-refresh-token',
        );
        await _storage.saveUser(user);
        return user;
      }

      final data = await _provider.login(
        username: username,
        password: password,
      );
      final user = UserModel.fromJson(data);
      // dummyjson returns `accessToken` (newer) or `token` (older).
      final access = (data['accessToken'] ?? data['token']) as String?;
      final refresh = data['refreshToken'] as String?;
      if (access != null && access.isNotEmpty) {
        await _secureStorage.saveTokens(
          accessToken: access,
          refreshToken: refresh,
        );
      }
      await _storage.saveUser(user);
      return user;
    });
  }

  Future<ApiResult<UserModel>> fetchProfile() {
    return guard(() async {
      if (_config.useMock) {
        await Future<void>.delayed(_config.mockLatency);
        return _storage.user ?? MockData.user;
      }
      return _provider.me();
    });
  }

  /// Attempts to exchange the stored refresh token for a new token pair.
  ///
  /// Returns true when new tokens are saved and the session is extended.
  /// Returns false (never throws) so callers treat false as "session dead".
  Future<bool> refreshSession() async {
    if (_config.useMock) {
      await Future<void>.delayed(_config.mockLatency);
      await _secureStorage.saveTokens(
        accessToken: 'mock-access-refreshed',
        refreshToken: 'mock-refresh-refreshed',
      );
      return true;
    }

    final refreshTokenValue = _secureStorage.refreshToken;
    if (refreshTokenValue == null || refreshTokenValue.isEmpty) return false;

    try {
      final data = await _provider.refresh(refresh: refreshTokenValue);
      final access = (data['accessToken'] ?? data['token']) as String?;
      final newRefresh = data['refreshToken'] as String?;
      if (access == null || access.isEmpty) return false;
      await _secureStorage.saveTokens(
        accessToken: access,
        refreshToken: newRefresh,
      );
      return true;
    } catch (e, st) {
      AppLogger.e('Token refresh failed', tag: 'AUTH', error: e, stackTrace: st);
      return false;
    }
  }

  Future<void> logout() async {
    await _secureStorage.clearTokens();
    await _storage.clearUser();
  }
}
