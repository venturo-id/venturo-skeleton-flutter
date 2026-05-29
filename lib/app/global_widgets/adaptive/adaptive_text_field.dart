import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';

/// The raw, unlabelled input box. CupertinoTextField on iOS, Material TextField
/// on Android. For a labelled + validated field use `AppTextField`, which wraps
/// this widget.
class AdaptiveTextField extends StatelessWidget {
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final bool obscureText;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final bool hasError;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final Widget? prefix;
  final Widget? suffix;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final List<TextInputFormatter>? inputFormatters;

  const AdaptiveTextField({
    super.key,
    this.controller,
    this.focusNode,
    this.hint,
    this.obscureText = false,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.hasError = false,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.prefix,
    this.suffix,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.inputFormatters,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveMaxLines = obscureText ? 1 : maxLines;

    if (AppPlatform.isCupertino) {
      final borderColor = hasError
          ? AppColors.danger
          : (context.isDarkMode ? AppColors.borderDark : AppColors.border);
      return CupertinoTextField(
        controller: controller,
        focusNode: focusNode,
        placeholder: hint,
        obscureText: obscureText,
        enabled: enabled,
        readOnly: readOnly,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        onChanged: onChanged,
        onSubmitted: onSubmitted,
        onTap: onTap,
        maxLines: effectiveMaxLines,
        minLines: minLines,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.lg,
          vertical: AppSizes.md + 2,
        ),
        prefix: prefix == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(left: AppSizes.md),
                child: prefix,
              ),
        suffix: suffix == null
            ? null
            : Padding(
                padding: const EdgeInsets.only(right: AppSizes.md),
                child: suffix,
              ),
        style: context.textTheme.bodyLarge,
        placeholderStyle: context.textTheme.bodyLarge?.copyWith(
          color: AppColors.textTertiary,
        ),
        decoration: BoxDecoration(
          color: context.theme.inputDecorationTheme.fillColor,
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
          border: Border.all(color: borderColor, width: hasError ? 1.5 : 1),
        ),
      );
    }

    // Material
    final theme = context.theme;
    OutlineInputBorder? errorBorder() => hasError
        ? OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            borderSide: const BorderSide(color: AppColors.danger, width: 1.5),
          )
        : null;

    return TextField(
      controller: controller,
      focusNode: focusNode,
      obscureText: obscureText,
      enabled: enabled,
      readOnly: readOnly,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      onTap: onTap,
      maxLines: effectiveMaxLines,
      minLines: minLines,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      style: context.textTheme.bodyLarge,
      decoration: InputDecoration(
        hintText: hint,
        counterText: maxLength != null ? null : '',
        prefixIcon: prefix,
        suffixIcon: suffix,
        enabledBorder:
            errorBorder() ?? theme.inputDecorationTheme.enabledBorder,
        focusedBorder:
            errorBorder() ?? theme.inputDecorationTheme.focusedBorder,
      ),
    );
  }
}
