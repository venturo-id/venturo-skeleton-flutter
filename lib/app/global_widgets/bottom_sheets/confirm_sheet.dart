import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';

/// A confirmation rendered as a bottom sheet (alternative to AppDialog.confirm
/// when you want a sheet style). Returns true on confirm.
class ConfirmSheet {
  ConfirmSheet._();

  static Future<bool> show({
    required String title,
    String? message,
    String confirmText = AppStrings.confirm,
    String cancelText = AppStrings.cancel,
    bool destructive = false,
  }) async {
    final result = await AppBottomSheet.show<bool>(
      showHandle: true,
      child: Builder(
        builder: (context) => Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap(AppSizes.sm),
            Text(title, style: context.textTheme.titleLarge),
            if (message != null) ...[
              const Gap(AppSizes.sm),
              Text(
                message,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
            const Gap(AppSizes.xl),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: cancelText,
                    onPressed: () => Navigator.of(context).pop(false),
                    variant: AppButtonVariant.outline,
                  ),
                ),
                const Gap(AppSizes.md),
                Expanded(
                  child: AppButton(
                    label: confirmText,
                    onPressed: () => Navigator.of(context).pop(true),
                    variant: destructive
                        ? AppButtonVariant.danger
                        : AppButtonVariant.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    return result ?? false;
  }
}
