import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';

/// The base modal bottom sheet for the whole app. Adds a drag handle, an
/// optional title bar with a close button, keyboard-aware bottom padding, and a
/// max-height cap. Build richer sheets (selection, confirm, pickers) on top of
/// this instead of calling `showModalBottomSheet` directly.
class AppBottomSheet {
  AppBottomSheet._();

  static Future<T?> show<T>({
    required Widget child,
    String? title,
    bool showHandle = true,
    bool isDismissible = true,
    bool enableDrag = true,
    double maxHeightFactor = 0.9,
    EdgeInsetsGeometry contentPadding = const EdgeInsets.fromLTRB(
      AppSizes.lg,
      0,
      AppSizes.lg,
      AppSizes.lg,
    ),
  }) {
    final context = Get.context!;
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      useSafeArea: true,
      backgroundColor: Theme.of(context).bottomSheetTheme.backgroundColor,
      builder: (ctx) => _AppBottomSheetShell(
        title: title,
        showHandle: showHandle,
        maxHeightFactor: maxHeightFactor,
        contentPadding: contentPadding,
        child: child,
      ),
    );
  }
}

class _AppBottomSheetShell extends StatelessWidget {
  final Widget child;
  final String? title;
  final bool showHandle;
  final double maxHeightFactor;
  final EdgeInsetsGeometry contentPadding;

  const _AppBottomSheetShell({
    required this.child,
    required this.title,
    required this.showHandle,
    required this.maxHeightFactor,
    required this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final maxHeight = context.screenHeight * maxHeightFactor;

    return Padding(
      // Lift the sheet above the keyboard when an input is focused.
      padding: EdgeInsets.only(bottom: context.viewInsets.bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (showHandle)
              Container(
                margin: const EdgeInsets.only(top: AppSizes.md),
                width: AppSizes.bottomSheetHandleWidth,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.textTertiary.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(AppSizes.radiusFull),
                ),
              ),
            if (title != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSizes.lg,
                  AppSizes.md,
                  AppSizes.sm,
                  AppSizes.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(title!, style: context.textTheme.titleMedium),
                    ),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      behavior: HitTestBehavior.opaque,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSizes.xs),
                        child: Icon(
                          AdaptiveIcons.close,
                          size: AppSizes.iconSm,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            Flexible(
              child: Padding(padding: contentPadding, child: child),
            ),
          ],
        ),
      ),
    );
  }
}
