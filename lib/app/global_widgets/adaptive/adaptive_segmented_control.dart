import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// Segmented picker — CupertinoSlidingSegmentedControl on iOS, Material 3
/// SegmentedButton on Android. Use when the user must choose exactly one
/// value from a small, fixed set (2–5 options).
///
/// Example:
/// ```dart
/// AdaptiveSegmentedControl<String>(
///   values: const {'day': 'Day', 'week': 'Week', 'month': 'Month'},
///   selected: controller.period.value,
///   onChanged: controller.setPeriod,
/// )
/// ```
class AdaptiveSegmentedControl<T extends Object> extends StatelessWidget {
  final Map<T, String> values;
  final T selected;
  final ValueChanged<T> onChanged;

  const AdaptiveSegmentedControl({
    super.key,
    required this.values,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return CupertinoSlidingSegmentedControl<T>(
        groupValue: selected,
        onValueChanged: (value) {
          if (value != null) onChanged(value);
        },
        children: {
          for (final entry in values.entries)
            entry.key: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Text(entry.value),
            ),
        },
        thumbColor: AppColors.surface,
        backgroundColor: CupertinoColors.tertiarySystemFill,
      );
    }

    return SegmentedButton<T>(
      segments: values.entries
          .map(
            (entry) => ButtonSegment<T>(
              value: entry.key,
              label: Text(entry.value),
            ),
          )
          .toList(),
      selected: {selected},
      onSelectionChanged: (set) {
        if (set.isNotEmpty) onChanged(set.first);
      },
      multiSelectionEnabled: false,
      style: ButtonStyle(
        foregroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.surface
              : AppColors.primary,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? AppColors.primary
              : null,
        ),
      ),
    );
  }
}
