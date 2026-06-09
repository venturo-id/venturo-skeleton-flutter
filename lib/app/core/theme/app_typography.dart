import 'package:flutter/material.dart';

/// Builds the Material [TextTheme]. We rely on the platform default font
/// (San Francisco on iOS, Roboto on Android) so text feels native; swap in a
/// custom family via [fontFamily] + pubspec fonts if branding requires it.
///
/// [scale] is the user-controlled text-size multiplier (1.0 = default, 0.85
/// = compact, 1.4 = large). Powered by TypographyService.
class AppTypography {
  AppTypography._();

  static const String? fontFamily = null; // e.g. 'Inter'

  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
    double scale = 1.0,
  }) {
    TextStyle s(
      double size,
      FontWeight weight,
      double height, {
      double letterSpacing = 0,
      Color? color,
    }) =>
        TextStyle(
          fontSize: size * scale,
          fontWeight: weight,
          height: height,
          letterSpacing: letterSpacing,
          color: color ?? primary,
        );

    return TextTheme(
      displayLarge: s(32, FontWeight.w700, 1.2, letterSpacing: -0.5),
      headlineMedium: s(24, FontWeight.w700, 1.25, letterSpacing: -0.3),
      titleLarge: s(20, FontWeight.w600, 1.3),
      titleMedium: s(16, FontWeight.w600, 1.35),
      titleSmall: s(14, FontWeight.w600, 1.35),
      bodyLarge: s(16, FontWeight.w400, 1.45),
      bodyMedium: s(14, FontWeight.w400, 1.45),
      bodySmall: s(12, FontWeight.w400, 1.4, color: secondary),
      labelLarge: s(14, FontWeight.w600, 1.2),
      labelMedium: s(12, FontWeight.w500, 1.2, color: secondary),
      labelSmall: s(11, FontWeight.w500, 1.2, letterSpacing: 0.2, color: secondary),
    );
  }
}
