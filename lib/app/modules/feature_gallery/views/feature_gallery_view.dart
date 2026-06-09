import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/controllers/feature_gallery_controller.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/models/feature_entry.dart';

class FeatureGalleryView extends GetView<FeatureGalleryController> {
  const FeatureGalleryView({super.key});

  @override
  Widget build(BuildContext context) {
    final entries = controller.entries;
    return AdaptiveScaffold(
      title: 'gallery.title'.tr,
      body: ListView.separated(
        padding: const EdgeInsets.all(AppSizes.lg),
        itemCount: entries.length + 1,
        separatorBuilder: (_, __) => const Gap(AppSizes.sm),
        itemBuilder: (context, index) {
          if (index == 0) return _header(context, entries.length);
          return _FeatureTile(entry: entries[index - 1]);
        },
      ),
    );
  }

  Widget _header(BuildContext context, int count) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('gallery.title'.tr, style: context.textTheme.headlineMedium),
          const Gap(AppSizes.xs),
          Text(
            'gallery.subtitle'.tr,
            style: context.textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const Gap(AppSizes.xs),
          Text(
            '$count demos',
            style: context.textTheme.labelMedium?.copyWith(
              color: AppColors.textTertiary,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  final FeatureEntry entry;
  const _FeatureTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AppCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        onTap: () => Get.toNamed(entry.route),
        child: Padding(
          padding: const EdgeInsets.all(AppSizes.md),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                ),
                child: Icon(entry.icon, color: scheme.primary),
              ),
              const Gap(AppSizes.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(entry.title, style: context.textTheme.titleSmall),
                    const Gap(AppSizes.xxs),
                    Text(
                      entry.description,
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
