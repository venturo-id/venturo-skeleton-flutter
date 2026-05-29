import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// `Switch.adaptive` already renders a CupertinoSwitch on iOS; this wrapper just
/// pins the brand color so toggles look consistent.
class AdaptiveSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Color? activeColor;

  const AdaptiveSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    return Switch.adaptive(
      value: value,
      onChanged: onChanged,
      activeColor: activeColor ?? AppColors.primary,
    );
  }
}
