import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';

/// A bordered surface container with consistent radius and optional tap ripple.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSizes.lg),
    this.onTap,
    this.color,
    this.radius = AppSizes.radiusLg,
  });

  @override
  Widget build(BuildContext context) {
    final bg =
        color ?? (context.isDarkMode ? AppColors.cardDark : AppColors.card);
    final borderColor = context.isDarkMode
        ? AppColors.borderDark
        : AppColors.border;

    final content = Padding(padding: padding, child: child);

    return Material(
      color: bg,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(color: borderColor),
      ),
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
  }
}
