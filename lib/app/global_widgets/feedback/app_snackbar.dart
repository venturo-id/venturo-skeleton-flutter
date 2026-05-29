import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';

/// Toast-style notifications shown via GetX overlay (works without a
/// BuildContext, so controllers can call it directly). Use the named variants
/// rather than `Get.snackbar` so styling stays consistent.
class AppSnackbar {
  AppSnackbar._();

  static void success(String message, {String? title}) =>
      _show(message, title ?? 'Success', AppColors.success, Icons.check_circle);

  static void error(String message, {String? title}) =>
      _show(message, title ?? 'Error', AppColors.danger, Icons.error);

  static void warning(String message, {String? title}) => _show(
    message,
    title ?? 'Warning',
    AppColors.warning,
    Icons.warning_amber_rounded,
  );

  static void info(String message, {String? title}) =>
      _show(message, title ?? 'Info', AppColors.info, Icons.info_outline);

  static void _show(String message, String title, Color color, IconData icon) {
    if (Get.isSnackbarOpen) Get.closeAllSnackbars();
    Get.rawSnackbar(
      titleText: Text(
        title,
        style: const TextStyle(
          color: AppColors.white,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
      messageText: Text(
        message,
        style: const TextStyle(color: AppColors.white, fontSize: 13),
      ),
      icon: Icon(icon, color: AppColors.white),
      backgroundColor: color,
      borderRadius: AppSizes.radiusMd,
      margin: const EdgeInsets.all(AppSizes.md),
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 350),
      dismissDirection: DismissDirection.horizontal,
    );
  }
}
