import 'package:flutter/material.dart' show ThemeMode;
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/data/models/user_model.dart';
import 'package:venturo_skeleton/app/data/repositories/auth_repository.dart';
import 'package:venturo_skeleton/app/data/services/storage_service.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

class ProfileController extends BaseController {
  final AuthRepository _authRepository = Get.find();
  final StorageService _storage = Get.find();

  final Rxn<UserModel> user = Rxn<UserModel>();
  final Rx<ThemeMode> themeMode = ThemeMode.system.obs;
  final RxBool notificationsEnabled = true.obs;

  String get themeLabel => switch (themeMode.value) {
    ThemeMode.light => 'Light',
    ThemeMode.dark => 'Dark',
    ThemeMode.system => 'System',
  };

  @override
  void onInit() {
    super.onInit();
    user.value = _authRepository.cachedUser;
    themeMode.value = _parseTheme(_storage.themeMode);
    loadProfile();
  }

  Future<void> loadProfile() => runGuarded(
    _authRepository.fetchProfile,
    showLoading: user.value == null,
    onSuccess: (data) => user.value = data,
  );

  void setTheme(ThemeMode mode) {
    themeMode.value = mode;
    Get.changeThemeMode(mode);
    _storage.saveThemeMode(mode.name);
  }

  void toggleNotifications(bool value) => notificationsEnabled.value = value;

  Future<void> performLogout() async {
    await _authRepository.logout();
    Get.offAllNamed(Routes.login);
  }

  ThemeMode _parseTheme(String raw) => switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
