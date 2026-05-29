import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';

/// One option in an action sheet.
class AppActionSheetItem {
  final String label;
  final IconData? icon;
  final bool destructive;
  final VoidCallback onTap;

  const AppActionSheetItem({
    required this.label,
    required this.onTap,
    this.icon,
    this.destructive = false,
  });
}

/// Adaptive action sheet: CupertinoActionSheet on iOS, a Material modal list on
/// Android. The chosen item's [onTap] runs AFTER the sheet closes.
class AppActionSheet {
  AppActionSheet._();

  static Future<void> show({
    required List<AppActionSheetItem> items,
    String? title,
    String? message,
    bool showCancel = true,
    String cancelText = AppStrings.cancel,
  }) async {
    final context = Get.context!;

    if (AppPlatform.isCupertino) {
      final selected = await showCupertinoModalPopup<AppActionSheetItem>(
        context: context,
        builder: (ctx) => CupertinoActionSheet(
          title: title != null ? Text(title) : null,
          message: message != null ? Text(message) : null,
          actions: items
              .map(
                (item) => CupertinoActionSheetAction(
                  isDestructiveAction: item.destructive,
                  onPressed: () => Navigator.of(ctx).pop(item),
                  child: Text(item.label),
                ),
              )
              .toList(),
          cancelButton: showCancel
              ? CupertinoActionSheetAction(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: Text(cancelText),
                )
              : null,
        ),
      );
      selected?.onTap();
      return;
    }

    final selected = await showModalBottomSheet<AppActionSheetItem>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null || message != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null)
                      Text(title, style: Theme.of(ctx).textTheme.titleMedium),
                    if (message != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(
                          message,
                          style: Theme.of(ctx).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ...items.map(
              (item) => ListTile(
                leading: item.icon != null
                    ? Icon(
                        item.icon,
                        color: item.destructive ? AppColors.danger : null,
                      )
                    : null,
                title: Text(
                  item.label,
                  style: TextStyle(
                    color: item.destructive ? AppColors.danger : null,
                  ),
                ),
                onTap: () => Navigator.of(ctx).pop(item),
              ),
            ),
          ],
        ),
      ),
    );
    selected?.onTap();
  }
}
