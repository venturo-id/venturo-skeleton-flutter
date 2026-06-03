import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// Range slider — CupertinoSlider on iOS, Material Slider on Android.
/// Both expose the same API so call sites are platform-agnostic.
///
/// [divisions] snaps the thumb to discrete steps; omit for continuous.
/// [activeColor] overrides the brand primary for special cases.
class AdaptiveSlider extends StatelessWidget {
  final double value;
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;
  final int? divisions;
  final Color? activeColor;

  const AdaptiveSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0.0,
    this.max = 1.0,
    this.divisions,
    this.activeColor,
  });

  @override
  Widget build(BuildContext context) {
    final color = activeColor ?? AppColors.primary;

    if (AppPlatform.isCupertino) {
      return CupertinoSlider(
        value: value,
        onChanged: onChanged,
        min: min,
        max: max,
        divisions: divisions,
        activeColor: color,
      );
    }

    return Slider(
      value: value,
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      activeColor: color,
    );
  }
}
