import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/images/app_network_image.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/global_widgets/shimmer/shimmer.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/cached_image/controllers/cached_image_controller.dart';

class CachedImageView extends GetView<CachedImageController> {
  const CachedImageView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Cached image',
      actions: [
        IconButton(
          tooltip: 'Clear image cache',
          icon: const Icon(Icons.cleaning_services_outlined),
          onPressed: controller.clearCache,
        ),
      ],
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.lg),
        children: [
          AppCard(
            color: AppColors.infoBg,
            padding: const EdgeInsets.all(AppSizes.md),
            child: Text(
              'Images fade in from a shimmer placeholder, persist to disk, and '
              'fall back to a broken-image glyph on failure. Use the broom '
              'icon to clear the cache and pull-to-refresh the grid.',
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.info,
              ),
            ),
          ),
          const Gap(AppSizes.lg),

          const SectionHeader(title: 'Single image — shimmer → fade in'),
          const Gap(AppSizes.sm),
          AppNetworkImage(
            url: CachedImageController.sampleUrls.first,
            height: 220,
          ),
          const Gap(AppSizes.lg),

          const SectionHeader(title: 'Error state'),
          const Gap(AppSizes.sm),
          const AppNetworkImage(
            url: CachedImageController.brokenUrl,
            height: 140,
          ),
          const Gap(AppSizes.lg),

          const SectionHeader(title: 'Avatar variant'),
          const Gap(AppSizes.sm),
          Row(
            children: [
              for (int i = 0; i < 4; i++) ...[
                _Avatar(url: CachedImageController.sampleUrls[i + 1]),
                const Gap(AppSizes.md),
              ],
            ],
          ),
          const Gap(AppSizes.lg),

          const SectionHeader(title: 'Grid — disk cached'),
          const Gap(AppSizes.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              mainAxisSpacing: AppSizes.sm,
              crossAxisSpacing: AppSizes.sm,
            ),
            itemCount: CachedImageController.sampleUrls.length,
            itemBuilder: (context, i) => GestureDetector(
              onLongPress: () => controller.copyUrl(
                CachedImageController.sampleUrls[i],
              ),
              child: AppNetworkImage(
                url: CachedImageController.sampleUrls[i],
                radius: AppSizes.radiusSm,
              ),
            ),
          ),
          const Gap(AppSizes.lg),

          const SectionHeader(title: 'Raw CachedNetworkImage — fade + progress'),
          const Gap(AppSizes.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            child: CachedNetworkImage(
              imageUrl: CachedImageController.sampleUrls[5],
              height: 200,
              fit: BoxFit.cover,
              fadeInDuration: const Duration(milliseconds: 350),
              fadeOutDuration: const Duration(milliseconds: 120),
              progressIndicatorBuilder: (context, _, progress) => SizedBox(
                height: 200,
                child: Center(
                  child: CircularProgressIndicator(
                    value: progress.progress,
                    strokeWidth: 2,
                  ),
                ),
              ),
              errorWidget: (_, __, ___) => const SizedBox(
                height: 200,
                child: Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          ),
          const Gap(AppSizes.xxxl),
        ],
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String url;
  const _Avatar({required this.url});

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      imageBuilder: (context, imageProvider) => Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
        ),
      ),
      placeholder: (_, __) => const ShimmerLoading(
        child: ShimmerBox(width: 56, height: 56, radius: 28),
      ),
      errorWidget: (_, __, ___) => const CircleAvatar(
        radius: 28,
        backgroundColor: AppColors.background,
        child: Icon(Icons.person_outline, color: AppColors.textTertiary),
      ),
    );
  }
}
