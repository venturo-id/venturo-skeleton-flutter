import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/i18n/controllers/i18n_controller.dart';
import 'package:venturo_skeleton/app/shared/services/locale_service.dart';

class I18nView extends GetView<I18nController> {
  const I18nView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'i18n.title'.tr,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Obx(() {
              final current = controller.localeService.current.value;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SectionHeader(title: 'i18n.currentLanguage'.tr),
                  const Gap(AppSizes.md),
                  Wrap(
                    spacing: AppSizes.sm,
                    runSpacing: AppSizes.sm,
                    children: LocaleService.supported.map((locale) {
                      final isSelected = locale.code == current.code;
                      return GestureDetector(
                        onTap: () => controller.setLocale(locale.code),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 100,
                          decoration: BoxDecoration(
                            borderRadius:
                                BorderRadius.circular(AppSizes.radiusLg),
                            border: Border.all(
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: isSelected ? 2.5 : 1,
                            ),
                          ),
                          child: AppCard(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSizes.md,
                              vertical: AppSizes.md,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  locale.flag,
                                  style: const TextStyle(fontSize: 32),
                                  textAlign: TextAlign.center,
                                ),
                                const Gap(AppSizes.xs),
                                Text(
                                  locale.nativeLabel,
                                  style: Theme.of(context).textTheme.labelLarge,
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const Gap(AppSizes.xxs),
                                Text(
                                  locale.label,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: AppColors.textSecondary),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              );
            }),
            const Gap(AppSizes.xxl),
            SectionHeader(title: 'i18n.subtitle'.tr),
            const Gap(AppSizes.md),
            Obx(() {
              // Accessing current triggers rebuild when locale changes.
              final _ = controller.localeService.current.value;
              return AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'i18n.sampleHeadline'.tr,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const Gap(AppSizes.sm),
                    Text(
                      'i18n.sampleBody'.tr,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const Gap(AppSizes.lg),
                    AppButton(
                      label: 'common.save'.tr,
                      onPressed: () {},
                    ),
                    const Gap(AppSizes.sm),
                    AppButton(
                      label: 'common.cancel'.tr,
                      onPressed: () {},
                      variant: AppButtonVariant.outline,
                    ),
                    const Gap(AppSizes.sm),
                    AppButton(
                      label: 'common.delete'.tr,
                      onPressed: () {},
                      variant: AppButtonVariant.danger,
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
