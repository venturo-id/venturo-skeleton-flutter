import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shorebird_code_push/shorebird_code_push.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';

/// Checks for Shorebird OTA patches on startup and notifies the user when one
/// is downloaded and ready to apply on the next cold restart.
///
/// No-ops silently in debug / non-Shorebird builds — [ShorebirdCodePush.isShorebirdAvailable]
/// returns false and the class does nothing.
class UpdateService extends GetxService {
  final _codePush = ShorebirdCodePush();

  @override
  void onInit() {
    super.onInit();
    // Defer until the app is fully painted so the snackbar overlay is ready.
    Future<void>.delayed(const Duration(seconds: 3), _checkAndApply);
  }

  Future<void> _checkAndApply() async {
    if (!_codePush.isShorebirdAvailable()) return;
    try {
      // Patch already downloaded on a previous run — just notify.
      if (await _codePush.isNewPatchReadyToInstall()) {
        _notifyRestart();
        return;
      }
      // Download if a new patch exists on the server.
      if (await _codePush.isNewPatchAvailableForDownload()) {
        await _codePush.downloadUpdateIfAvailable();
        _notifyRestart();
      }
    } catch (_) {
      // No network, non-Shorebird release build, etc. — fail silently.
    }
  }

  void _notifyRestart() {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    Get.rawSnackbar(
      titleText: const Text(
        'Update tersedia',
        style: TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      messageText: const Text(
        'Versi baru sudah diunduh. Tutup dan buka ulang aplikasi untuk menerapkan update.',
        style: TextStyle(color: AppColors.white, fontSize: 13),
      ),
      icon: const Icon(Icons.system_update_outlined, color: AppColors.white),
      mainButton: TextButton(
        onPressed: Get.closeAllSnackbars,
        child: const Text('OK', style: TextStyle(color: AppColors.white)),
      ),
      backgroundColor: AppColors.success,
      borderRadius: AppSizes.radiusMd,
      margin: const EdgeInsets.all(AppSizes.md),
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 10),
      animationDuration: const Duration(milliseconds: 350),
    );
  }
}
