import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_chip.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/color_palette/controllers/color_palette_controller.dart';
import 'package:venturo_skeleton/app/shared/services/theme_preset_service.dart';

class ColorPaletteView extends GetView<ColorPaletteController> {
  const ColorPaletteView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'palette.title'.tr,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(title: 'palette.subtitle'.tr),
            const Gap(AppSizes.md),
            Obx(() {
              final current = controller.themeService.current.value;
              return Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                children: ThemePresetService.presets.map((preset) {
                  final isSelected = preset.id == current.id;
                  return GestureDetector(
                    onTap: () => controller.selectPreset(preset.id),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 150,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                        border: Border.all(
                          color: isSelected
                              ? preset.primary
                              : AppColors.border,
                          width: isSelected ? 2.5 : 1,
                        ),
                      ),
                      child: AppCard(
                        padding: const EdgeInsets.all(AppSizes.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                _ColorSwatch(color: preset.primary),
                                const Gap(AppSizes.xs),
                                _ColorSwatch(color: preset.secondary),
                              ],
                            ),
                            const Gap(AppSizes.sm),
                            Text(
                              preset.label,
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            if (isSelected) ...[
                              const Gap(AppSizes.xs),
                              AppChip(
                                label: 'common.apply'.tr,
                                selected: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
            const Gap(AppSizes.xxl),
            SectionHeader(title: 'palette.preview'.tr),
            const Gap(AppSizes.md),
            Obx(() {
              // Reading current triggers rebuild when theme changes.
              final _ = controller.themeService.current.value;
              final primary = Theme.of(context).colorScheme.primary;
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      label: 'common.apply'.tr,
                      onPressed: () {},
                    ),
                    const Gap(AppSizes.sm),
                    AppButton(
                      label: 'common.cancel'.tr,
                      onPressed: () {},
                      variant: AppButtonVariant.outline,
                    ),
                    const Gap(AppSizes.sm),
                    Row(
                      children: [
                        AppChip(
                          label: 'common.done'.tr,
                          selected: true,
                          onTap: () {},
                        ),
                        const Gap(AppSizes.sm),
                        AppChip(
                          label: 'common.edit'.tr,
                          selected: false,
                          onTap: () {},
                        ),
                      ],
                    ),
                    const Gap(AppSizes.md),
                    Container(
                      height: 56,
                      decoration: BoxDecoration(
                        color: primary,
                        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'palette.preview'.tr,
                        style: Theme.of(context).textTheme.labelLarge
                            ?.copyWith(color: AppColors.white),
                      ),
                    ),
                  ],
                ),
              );
            }),
            const Gap(AppSizes.xxxl),
          ],
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  final Color color;

  const _ColorSwatch({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: AppColors.border),
      ),
    );
  }
}
