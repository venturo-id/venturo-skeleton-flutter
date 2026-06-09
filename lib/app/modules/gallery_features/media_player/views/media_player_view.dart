import 'package:chewie/chewie.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_loader.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/media_player/controllers/media_player_controller.dart';

class MediaPlayerView extends GetView<MediaPlayerController> {
  const MediaPlayerView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Media player',
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Load MP4',
                    icon: Icons.play_circle_outline,
                    onPressed: controller.loadMp4,
                  ),
                ),
                const Gap(AppSizes.md),
                Expanded(
                  child: AppButton(
                    label: 'Load HLS',
                    icon: Icons.stream,
                    onPressed: controller.loadHls,
                    variant: AppButtonVariant.secondary,
                  ),
                ),
              ],
            ),
            const Gap(AppSizes.lg),
            Obx(() {
              if (controller.isLoading) {
                return const SizedBox(
                  height: 200,
                  child: Center(child: AdaptiveLoader()),
                );
              }
              final chewie = controller.chewieController.value;
              if (chewie == null) {
                return AppCard(
                  child: SizedBox(
                    height: 160,
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.videocam_off_outlined,
                            size: AppSizes.iconXl,
                            color: AppColors.textTertiary,
                          ),
                          const Gap(AppSizes.sm),
                          Text(
                            'Pick a source to start',
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }
              return AspectRatio(
                aspectRatio: 16 / 9,
                child: Chewie(controller: chewie),
              );
            }),
            const Gap(AppSizes.lg),
            AppCard(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: AppSizes.iconSm,
                    color: AppColors.warning,
                  ),
                  const Gap(AppSizes.sm),
                  Expanded(
                    child: Text(
                      'HLS streams require network access. If using an emulator, ensure it has internet connectivity.',
                      style: context.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
