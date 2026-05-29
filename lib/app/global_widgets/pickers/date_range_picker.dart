import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/extensions/date_ext.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';

/// Adaptive date-RANGE picker. Android uses the Material range calendar; iOS
/// has no native range picker, so we build one from two CupertinoDatePickers
/// behind a Start/End segmented control. Returns null if cancelled.
class AppDateRangePicker {
  AppDateRangePicker._();

  static Future<DateTimeRange?> show({
    DateTimeRange? initial,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final context = Get.context!;
    final now = DateTime.now();
    final first = firstDate ?? DateTime(now.year - 5);
    final last = lastDate ?? DateTime(now.year + 5, 12, 31);

    if (AppPlatform.isCupertino) {
      return AppBottomSheet.show<DateTimeRange>(
        title: 'Select date range',
        child: _CupertinoRangeBody(
          initial:
              initial ??
              DateTimeRange(start: now.startOfDay, end: now.startOfDay),
          first: first,
          last: last,
        ),
      );
    }

    return showDateRangePicker(
      context: context,
      firstDate: first,
      lastDate: last,
      initialDateRange: initial,
    );
  }
}

class _CupertinoRangeBody extends StatefulWidget {
  final DateTimeRange initial;
  final DateTime first;
  final DateTime last;

  const _CupertinoRangeBody({
    required this.initial,
    required this.first,
    required this.last,
  });

  @override
  State<_CupertinoRangeBody> createState() => _CupertinoRangeBodyState();
}

class _CupertinoRangeBodyState extends State<_CupertinoRangeBody> {
  late DateTime _start = widget.initial.start;
  late DateTime _end = widget.initial.end;
  int _editing = 0; // 0 = start, 1 = end

  void _apply() {
    var start = _start;
    var end = _end;
    if (end.isBefore(start)) {
      final tmp = start;
      start = end;
      end = tmp;
    }
    Navigator.of(context).pop(DateTimeRange(start: start, end: end));
  }

  @override
  Widget build(BuildContext context) {
    final active = _editing == 0 ? _start : _end;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoSlidingSegmentedControl<int>(
          groupValue: _editing,
          children: {0: _segment('Start', _start), 1: _segment('End', _end)},
          onValueChanged: (v) => setState(() => _editing = v ?? 0),
        ),
        const Gap(AppSizes.md),
        SizedBox(
          height: 200,
          child: CupertinoDatePicker(
            key: ValueKey(_editing),
            mode: CupertinoDatePickerMode.date,
            initialDateTime: active,
            minimumDate: widget.first,
            maximumDate: widget.last,
            onDateTimeChanged: (d) {
              if (_editing == 0) {
                _start = d;
              } else {
                _end = d;
              }
            },
          ),
        ),
        const Gap(AppSizes.md),
        AppButton(label: AppStrings.apply, onPressed: _apply),
      ],
    );
  }

  Widget _segment(String label, DateTime date) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: context.textTheme.labelSmall),
          Text(
            date.format('dd MMM yyyy'),
            style: context.textTheme.labelLarge?.copyWith(
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}
