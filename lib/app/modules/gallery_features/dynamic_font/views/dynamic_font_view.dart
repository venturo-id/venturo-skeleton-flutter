import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_chip.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/dynamic_font/controllers/dynamic_font_controller.dart';
import 'package:venturo_skeleton/app/shared/services/typography_service.dart';

class DynamicFontView extends GetView<DynamicFontController> {
  const DynamicFontView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'font.title'.tr,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'font.subtitle'.tr,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const Gap(AppSizes.xxl),
            SectionHeader(title: 'font.family'.tr),
            const Gap(AppSizes.md),
            Obx(() {
              final currentFamily = controller.typographyService.family.value;
              return Wrap(
                spacing: AppSizes.sm,
                runSpacing: AppSizes.sm,
                children: TypographyService.families.map((f) {
                  return AppChip(
                    label: f.label,
                    selected: f.id == currentFamily.id,
                    onTap: () => controller.setFamily(f.id),
                  );
                }).toList(),
              );
            }),
            const Gap(AppSizes.xxl),
            SectionHeader(title: 'font.scale'.tr),
            const Gap(AppSizes.md),
            Obx(() {
              final scale = controller.typographyService.scale.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${scale.toStringAsFixed(2)}×',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Slider(
                    value: scale,
                    min: TypographyService.minScale,
                    max: TypographyService.maxScale,
                    divisions: 11,
                    onChanged: controller.setScale,
                  ),
                ],
              );
            }),
            const Gap(AppSizes.xxl),
            SectionHeader(title: 'font.sample'.tr),
            const Gap(AppSizes.md),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Display Large',
                    style: Theme.of(context).textTheme.displayLarge,
                  ),
                  const Gap(AppSizes.sm),
                  Text(
                    'Headline Medium',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const Gap(AppSizes.sm),
                  Text(
                    'Title Large',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const Gap(AppSizes.sm),
                  Text(
                    'Body Large',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  const Gap(AppSizes.sm),
                  Text(
                    'Body Medium',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const Gap(AppSizes.sm),
                  Text(
                    'Body Small',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const Gap(AppSizes.sm),
                  Text(
                    'Label Small',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                  const Gap(AppSizes.lg),
                  Text(
                    'font.sample'.tr,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            const Gap(AppSizes.xxxl),
          ],
        ),
      ),
    );
  }
}
