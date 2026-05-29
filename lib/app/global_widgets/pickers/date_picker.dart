import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/app_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';

/// Adaptive single-date picker: Material calendar dialog on Android, a
/// CupertinoDatePicker in a bottom sheet on iOS. Returns null if cancelled.
class AppDatePicker {
  AppDatePicker._();

  static Future<DateTime?> show({
    DateTime? initial,
    DateTime? firstDate,
    DateTime? lastDate,
  }) async {
    final context = Get.context!;
    final init = initial ?? DateTime.now();
    final first = firstDate ?? DateTime(init.year - 100);
    final last = lastDate ?? DateTime(init.year + 10, 12, 31);
    final clampedInit = init.isBefore(first)
        ? first
        : (init.isAfter(last) ? last : init);

    if (AppPlatform.isCupertino) {
      return AppBottomSheet.show<DateTime>(
        title: 'Select date',
        child: _CupertinoDatePickerBody(
          initial: clampedInit,
          first: first,
          last: last,
        ),
      );
    }

    return showDatePicker(
      context: context,
      initialDate: clampedInit,
      firstDate: first,
      lastDate: last,
    );
  }
}

class _CupertinoDatePickerBody extends StatefulWidget {
  final DateTime initial;
  final DateTime first;
  final DateTime last;

  const _CupertinoDatePickerBody({
    required this.initial,
    required this.first,
    required this.last,
  });

  @override
  State<_CupertinoDatePickerBody> createState() =>
      _CupertinoDatePickerBodyState();
}

class _CupertinoDatePickerBodyState extends State<_CupertinoDatePickerBody> {
  late DateTime _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          height: 216,
          child: CupertinoDatePicker(
            mode: CupertinoDatePickerMode.date,
            initialDateTime: widget.initial,
            minimumDate: widget.first,
            maximumDate: widget.last,
            onDateTimeChanged: (d) => _value = d,
          ),
        ),
        const Gap(AppSizes.md),
        AppButton(
          label: AppStrings.done,
          onPressed: () => Navigator.of(context).pop(_value),
        ),
      ],
    );
  }
}
