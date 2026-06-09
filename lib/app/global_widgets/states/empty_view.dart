import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';

/// Friendly empty-state placeholder with an optional call to action.
class EmptyView extends StatelessWidget {
  final String title;
  final String? message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  const EmptyView({
    super.key,
    this.title = AppStrings.emptyTitle,
    this.message = AppStrings.emptyMessage,
    this.icon,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    // Stays centered when there's room; scrolls when the parent is too short
    // (e.g. landscape phones or constrained tab regions) so the column can't
    // overflow.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.xxl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon ?? AdaptiveIcons.empty,
                    size: AppSizes.iconXl,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: AppSizes.lg),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: context.textTheme.titleMedium,
                  ),
                  if (message != null) ...[
                    const SizedBox(height: AppSizes.xs),
                    Text(
                      message!,
                      textAlign: TextAlign.center,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  if (actionLabel != null && onAction != null) ...[
                    const SizedBox(height: AppSizes.xl),
                    AppButton(
                      label: actionLabel!,
                      onPressed: onAction,
                      variant: AppButtonVariant.outline,
                      expand: false,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
