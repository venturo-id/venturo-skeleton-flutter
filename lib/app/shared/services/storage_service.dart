import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:venturo_skeleton/app/core/constants/storage_keys.dart';
import 'package:venturo_skeleton/app/shared/models/user_model.dart';

/// Typed wrapper around get_storage for NON-SENSITIVE values (cached user
/// profile, theme, UI prefs). Auth tokens are NOT stored here — they live in
/// [SecureStorageService] (Keychain/Keystore). Registered as a permanent
/// [GetxService] in `bootstrap()`.
class StorageService extends GetxService {
  final GetStorage _box;
  StorageService(this._box);

  // ---- Cached user profile (non-sensitive) ----
  UserModel? get user {
    final raw = _box.read<String>(StorageKeys.user);
    if (raw == null) return null;
    try {
      return UserModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUser(UserModel user) =>
      _box.write(StorageKeys.user, jsonEncode(user.toJson()));

  Future<void> clearUser() => _box.remove(StorageKeys.user);

  // ---- Theme ----
  String get themeMode => _box.read<String>(StorageKeys.themeMode) ?? 'system';
  Future<void> saveThemeMode(String mode) =>
      _box.write(StorageKeys.themeMode, mode);

  // ---- Platform override (Components Gallery demo) ----
  bool? get platformOverride => _box.read<bool>(StorageKeys.platformOverride);
  Future<void> savePlatformOverride(bool? value) async {
    if (value == null) {
      await _box.remove(StorageKeys.platformOverride);
    } else {
      await _box.write(StorageKeys.platformOverride, value);
    }
  }
}
