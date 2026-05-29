import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_loader.dart';

enum AppButtonVariant { primary, secondary, outline, text, danger }

enum AppButtonSize { normal, small }

/// The single button used across the app. It renders a consistent visual style
/// for every [variant] but applies native press feedback per platform
/// (CupertinoButton fade on iOS, InkWell ripple on Android). Built-in loading
/// state and double-tap guard.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool loading;
  final bool expand;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.normal,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  bool get _enabled => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(context);
    final height = size == AppButtonSize.small
        ? AppSizes.buttonHeightSm
        : AppSizes.buttonHeight;

    final fg = _enabled
        ? style.foreground
        : style.foreground.withValues(alpha: 0.5);

    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      height: height,
      width: expand ? double.infinity : null,
      padding: EdgeInsets.symmetric(
        horizontal: variant == AppButtonVariant.text
            ? AppSizes.sm
            : AppSizes.xl,
      ),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _enabled
            ? style.background
            : style.background == Colors.transparent
            ? Colors.transparent
            : AppColors.disabled,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: style.border,
      ),
      child: loading
          ? AdaptiveLoader(size: 20, color: style.foreground)
          : Row(
              mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: AppSizes.iconSm, color: fg),
                  const SizedBox(width: AppSizes.sm),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.labelLarge?.copyWith(color: fg),
                  ),
                ),
              ],
            ),
    );

    if (AppPlatform.isCupertino) {
      return CupertinoButton(
        padding: EdgeInsets.zero,
        onPressed: _enabled ? onPressed : null,
        child: child,
      );
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _enabled ? onPressed : null,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        child: child,
      ),
    );
  }

  _ButtonStyle _resolveStyle(BuildContext context) {
    switch (variant) {
      case AppButtonVariant.primary:
        return const _ButtonStyle(
          background: AppColors.primary,
          foreground: AppColors.white,
        );
      case AppButtonVariant.danger:
        return const _ButtonStyle(
          background: AppColors.danger,
          foreground: AppColors.white,
        );
      case AppButtonVariant.secondary:
        return _ButtonStyle(
          background: context.isDarkMode
              ? AppColors.cardDark
              : AppColors.primaryLight,
          foreground: AppColors.primary,
        );
      case AppButtonVariant.outline:
        return _ButtonStyle(
          background: Colors.transparent,
          foreground: AppColors.primary,
          border: Border.all(color: AppColors.primary, width: 1.5),
        );
      case AppButtonVariant.text:
        return const _ButtonStyle(
          background: Colors.transparent,
          foreground: AppColors.primary,
        );
    }
  }
}

class _ButtonStyle {
  final Color background;
  final Color foreground;
  final BoxBorder? border;

  const _ButtonStyle({
    required this.background,
    required this.foreground,
    this.border,
  });
}
