import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';

/// Native-feeling search input — CupertinoSearchTextField on iOS,
/// a rounded-filled TextField with a leading search icon on Android.
///
/// Prefer the composed [SearchField] (in global_widgets) when you also need
/// debounce; this is the raw primitive.
///
/// Example:
/// ```dart
/// AdaptiveSearchField(
///   controller: _searchController,
///   placeholder: 'Search products',
///   onChanged: controller.onSearchChanged,
/// )
/// ```
class AdaptiveSearchField extends StatelessWidget {
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final String? placeholder;

  const AdaptiveSearchField({
    super.key,
    this.controller,
    this.onChanged,
    this.onSubmitted,
    this.placeholder,
  });

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return CupertinoSearchTextField(
        controller: controller,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        placeholder: placeholder,
      );
    }

    return TextField(
      controller: controller,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      textInputAction: TextInputAction.search,
      style: context.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: placeholder,
        prefixIcon: Icon(
          AdaptiveIcons.search,
          size: AppSizes.iconSm,
          color: AppColors.textTertiary,
        ),
        filled: true,
        fillColor: context.isDarkMode ? AppColors.surfaceDark : AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: AppSizes.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          borderSide: BorderSide(
            color: context.isDarkMode ? AppColors.borderDark : AppColors.border,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          borderSide: BorderSide(
            color: context.isDarkMode ? AppColors.borderDark : AppColors.border,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusFull),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
