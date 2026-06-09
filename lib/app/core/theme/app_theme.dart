import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/theme/app_typography.dart';

/// Material themes for light & dark mode. The adaptive layer reads these tokens
/// so Cupertino widgets stay visually consistent with Material ones.
///
/// The [light] / [dark] factories take optional overrides so the Color Palette
/// and Dynamic Font demos can rebuild the theme at runtime via Get.changeTheme.
class AppTheme {
  AppTheme._();

  static ThemeData light({
    Color primary = AppColors.primary,
    Color secondary = AppColors.secondary,
    String? fontFamily,
    double fontScale = 1.0,
  }) {
    final colorScheme = ColorScheme.light(
      primary: primary,
      onPrimary: AppColors.white,
      secondary: secondary,
      onSecondary: AppColors.white,
      error: AppColors.danger,
      onError: AppColors.white,
      surface: AppColors.surface,
      onSurface: AppColors.textPrimary,
    );

    final textTheme = AppTypography.textTheme(
      primary: AppColors.textPrimary,
      secondary: AppColors.textSecondary,
      scale: fontScale,
    );

    return _base(
      brightness: Brightness.light,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: fontFamily,
      scaffoldBackground: AppColors.background,
      surface: AppColors.surface,
      border: AppColors.border,
      divider: AppColors.divider,
      hint: AppColors.textTertiary,
    );
  }

  static ThemeData dark({
    Color primary = AppColors.primary,
    Color secondary = AppColors.secondary,
    String? fontFamily,
    double fontScale = 1.0,
  }) {
    final colorScheme = ColorScheme.dark(
      primary: primary,
      onPrimary: AppColors.white,
      secondary: secondary,
      onSecondary: AppColors.white,
      error: AppColors.danger,
      onError: AppColors.white,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
    );

    final textTheme = AppTypography.textTheme(
      primary: AppColors.textPrimaryDark,
      secondary: AppColors.textSecondaryDark,
      scale: fontScale,
    );

    return _base(
      brightness: Brightness.dark,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: fontFamily,
      scaffoldBackground: AppColors.backgroundDark,
      surface: AppColors.surfaceDark,
      border: AppColors.borderDark,
      divider: AppColors.dividerDark,
      hint: AppColors.textTertiaryDark,
    );
  }

  static ThemeData _base({
    required Brightness brightness,
    required ColorScheme colorScheme,
    required TextTheme textTheme,
    required String? fontFamily,
    required Color scaffoldBackground,
    required Color surface,
    required Color border,
    required Color divider,
    required Color hint,
  }) {
    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          borderSide: BorderSide(color: color, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      textTheme: textTheme,
      fontFamily: fontFamily ?? AppTypography.fontFamily,
      scaffoldBackgroundColor: scaffoldBackground,
      dividerColor: divider,
      splashFactory: InkRipple.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: AppSizes.md,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: hint),
        enabledBorder: outline(border),
        focusedBorder: outline(colorScheme.primary, 1.5),
        errorBorder: outline(colorScheme.error),
        focusedErrorBorder: outline(colorScheme.error, 1.5),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          elevation: 0,
          minimumSize: const Size.fromHeight(AppSizes.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppSizes.radiusXl),
          ),
        ),
      ),
      dividerTheme: DividerThemeData(color: divider, thickness: 1, space: 1),
      listTileTheme: ListTileThemeData(
        iconColor: colorScheme.onSurface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
      ),
    );
  }
}
