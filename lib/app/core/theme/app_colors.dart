import 'package:flutter/widgets.dart';

/// Central color palette. NEVER hard-code a `Color(0x...)` inside a widget —
/// add it here and reference it, so theming stays consistent (see PATTERNS.md).
class AppColors {
  AppColors._();

  // ---- Brand ----
  static const Color primary = Color(0xFF2563EB); // blue-600
  static const Color primaryDark = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFFDBEAFE);
  static const Color secondary = Color(0xFF7C3AED);
  static const Color accent = Color(0xFF06B6D4);

  // ---- Semantic ----
  static const Color success = Color(0xFF16A34A);
  static const Color successBg = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningBg = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerBg = Color(0xFFFEE2E2);
  static const Color info = Color(0xFF0EA5E9);
  static const Color infoBg = Color(0xFFE0F2FE);

  // ---- Neutrals (light) ----
  static const Color background = Color(0xFFF6F7F9);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color card = Color(0xFFFFFFFF);
  static const Color border = Color(0xFFE5E7EB);
  static const Color divider = Color(0xFFEEF0F3);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color disabled = Color(0xFFD1D5DB);
  static const Color shimmerBase = Color(0xFFE6E8EB);
  static const Color shimmerHighlight = Color(0xFFF4F5F7);

  // ---- Neutrals (dark) ----
  static const Color backgroundDark = Color(0xFF0B0F14);
  static const Color surfaceDark = Color(0xFF121821);
  static const Color cardDark = Color(0xFF1B232E);
  static const Color borderDark = Color(0xFF2A3340);
  static const Color dividerDark = Color(0xFF222A34);
  static const Color textPrimaryDark = Color(0xFFF9FAFB);
  static const Color textSecondaryDark = Color(0xFF9AA4B2);
  static const Color textTertiaryDark = Color(0xFF6B7480);
  static const Color shimmerBaseDark = Color(0xFF1F2832);
  static const Color shimmerHighlightDark = Color(0xFF2A3540);

  // ---- Misc ----
  static const Color white = Color(0xFFFFFFFF);
  static const Color black = Color(0xFF000000);
  static const Color shadow = Color(0x14000000);
}
