import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/extensions/string_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/utils/formatters.dart';
import 'package:venturo_skeleton/app/shared/models/select_option.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/global_widgets/bottom_sheets/selection_bottom_sheet.dart';
import 'package:venturo_skeleton/app/global_widgets/inputs/search_field.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_chip.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/pickers/date_range_picker.dart';
import 'package:venturo_skeleton/app/modules/products/controllers/products_controller.dart';

/// Search + filter chips for the products list. Note the separation of
/// concerns: this VIEW widget opens the pickers/sheets, then hands the result to
/// the CONTROLLER via plain methods (the controller never imports a sheet).
class ProductsFilterBar extends StatelessWidget {
  final ProductsController controller;

  const ProductsFilterBar({super.key, required this.controller});

  Future<void> _pickCategory() async {
    const allValue = '';
    final options = [
      const SelectOption<String>(value: allValue, label: 'All categories'),
      ...controller.categories.map(
        (c) => SelectOption(value: c, label: c.titleizeSlug),
      ),
    ];
    final result = await SelectionBottomSheet.single<String>(
      title: 'Category',
      options: options,
      selected: controller.selectedCategory.value ?? allValue,
    );
    if (result != null) {
      controller.applyCategory(result.isEmpty ? null : result);
    }
  }

  Future<void> _pickDateRange() async {
    final range = await AppDateRangePicker.show(
      initial: controller.dateRange.value,
    );
    if (range != null) controller.applyDateRange(range);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.lg,
            AppSizes.sm,
            AppSizes.lg,
            AppSizes.sm,
          ),
          child: SearchField(
            hint: 'Search products',
            onChanged: controller.onSearchChanged,
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.lg),
            children: [
              Obx(
                () => AppChip(
                  label:
                      controller.selectedCategory.value?.titleizeSlug ??
                      'Category',
                  icon: AdaptiveIcons.filter,
                  selected: controller.selectedCategory.value != null,
                  onTap: _pickCategory,
                ),
              ),
              const Gap(AppSizes.sm),
              Obx(
                () => AppChip(
                  label: controller.dateRange.value != null
                      ? Formatters.dateRange(controller.dateRange.value!)
                      : 'Date range',
                  icon: AdaptiveIcons.calendar,
                  selected: controller.dateRange.value != null,
                  onTap: _pickDateRange,
                ),
              ),
              const Gap(AppSizes.sm),
              Obx(
                () => controller.hasActiveFilter
                    ? AppChip(
                        label: 'Clear',
                        icon: AdaptiveIcons.close,
                        onTap: controller.clearFilters,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
