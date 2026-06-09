import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/inputs/app_text_field.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/icon_picker/controllers/icon_picker_controller.dart';

class IconPickerView extends GetView<IconPickerController> {
  const IconPickerView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Icon picker',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(() {
              final icon = controller.selected.value;
              final name = controller.selectedName.value;
              if (icon == null) {
                return const AppCard(
                  child: Column(
                    children: [
                      Icon(
                        Icons.touch_app_outlined,
                        size: AppSizes.iconXl,
                        color: AppColors.textTertiary,
                      ),
                      Gap(AppSizes.sm),
                      Text(
                        'Tap an icon to select it',
                        style: TextStyle(
                          color: AppColors.textTertiary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                );
              }
              return AppCard(
                child: Row(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: AppColors.primaryLight,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      child: Icon(icon, size: 32, color: AppColors.primary),
                    ),
                    const Gap(AppSizes.lg),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name ?? '',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const Gap(AppSizes.xs),
                        const Text(
                          'Selected icon',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            const Gap(AppSizes.lg),
            AppTextField(
              controller: controller.searchController,
              hint: 'Search icons…',
              prefixIcon: Icons.search,
              onChanged: (value) => controller.query.value = value,
            ),
            const Gap(AppSizes.lg),
            Obx(() {
              final items = controller.filtered;
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSizes.xxxl),
                  child: Center(child: Text('No icons found')),
                );
              }
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: AppSizes.sm,
                  crossAxisSpacing: AppSizes.sm,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final entry = items[index];
                  final isSelected =
                      controller.selected.value == entry.icon;
                  return GestureDetector(
                    onTap: () => controller.selectIcon(entry),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primaryLight
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Tooltip(
                        message: entry.name,
                        child: Icon(
                          entry.icon,
                          size: AppSizes.iconMd,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
