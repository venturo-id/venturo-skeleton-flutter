import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';

/// A pill used for filters/tags. Shows a selected state and an optional
/// trailing delete affordance.
class AppChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final VoidCallback? onDeleted;
  final IconData? icon;

  const AppChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
    this.onDeleted,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final dark = context.isDarkMode;
    final bg = selected
        ? AppColors.primary
        : (dark ? AppColors.surfaceDark : AppColors.surface);
    final fg = selected
        ? AppColors.white
        : (dark ? AppColors.textPrimaryDark : AppColors.textPrimary);
    final borderColor = selected
        ? AppColors.primary
        : (dark ? AppColors.borderDark : AppColors.border);

    return Material(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSizes.radiusFull),
        side: BorderSide(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.md,
            vertical: AppSizes.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: AppSizes.iconSm, color: fg),
                const SizedBox(width: 6),
              ],
              Text(
                label,
                style: context.textTheme.labelLarge?.copyWith(color: fg),
              ),
              if (onDeleted != null) ...[
                const SizedBox(width: 6),
                GestureDetector(
                  onTap: onDeleted,
                  child: Icon(
                    AdaptiveIcons.close,
                    size: AppSizes.iconSm,
                    color: fg,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
