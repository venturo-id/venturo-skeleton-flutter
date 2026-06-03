import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// Platform checkbox — CupertinoCheckbox on iOS, Material Checkbox on Android.
///
/// [tristate] enables the indeterminate (null) state on Material only.
/// When [tristate] is true on iOS, the widget falls back to the Material
/// Checkbox because CupertinoCheckbox has no indeterminate state in the SDK.
///
/// Example:
/// ```dart
/// AdaptiveCheckbox(
///   value: controller.agreed.value,
///   onChanged: (v) => controller.agreed.value = v,
/// )
/// ```
class AdaptiveCheckbox extends StatelessWidget {
  final bool? value;
  final ValueChanged<bool?>? onChanged;
  final bool tristate;

  const AdaptiveCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.tristate = false,
  });

  @override
  Widget build(BuildContext context) {
    // CupertinoCheckbox has no indeterminate state, so fall back to Material
    // when the caller explicitly opts into tristate.
    if (AppPlatform.isCupertino && !tristate) {
      return CupertinoCheckbox(
        value: value ?? false,
        onChanged: onChanged,
        activeColor: AppColors.primary,
      );
    }

    return Checkbox(
      value: value,
      onChanged: onChanged,
      tristate: tristate,
      activeColor: AppColors.primary,
    );
  }
}
