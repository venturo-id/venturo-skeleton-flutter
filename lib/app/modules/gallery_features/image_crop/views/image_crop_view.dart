import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_loader.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_crop/controllers/image_crop_controller.dart';

class ImageCropView extends GetView<ImageCropController> {
  const ImageCropView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Image crop',
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Camera',
                    icon: Icons.camera_alt_outlined,
                    onPressed: controller.cropFromCamera,
                  ),
                ),
                const Gap(AppSizes.md),
                Expanded(
                  child: AppButton(
                    label: 'Gallery',
                    icon: Icons.photo_library_outlined,
                    onPressed: controller.cropFromGallery,
                    variant: AppButtonVariant.secondary,
                  ),
                ),
              ],
            ),
            const Gap(AppSizes.lg),
            Expanded(
              child: Obx(() {
                final source = controller.sourcePath.value;
                final cropped = controller.croppedPath.value;

                if (source == null) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.crop,
                          size: AppSizes.iconXl,
                          color: AppColors.textTertiary,
                        ),
                        const Gap(AppSizes.sm),
                        Text(
                          'No image selected',
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Gap(AppSizes.xs),
                        Text(
                          'Pick an image from camera or gallery to crop.',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }

                if (cropped == null) {
                  return const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AdaptiveLoader(),
                        Gap(AppSizes.sm),
                      ],
                    ),
                  );
                }

                return Column(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: _ImagePreview(
                              label: 'Original',
                              path: source,
                            ),
                          ),
                          const Gap(AppSizes.md),
                          Expanded(
                            child: _ImagePreview(
                              label: 'Cropped',
                              path: cropped,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Gap(AppSizes.lg),
                    AppButton(
                      label: 'Clear',
                      onPressed: controller.clear,
                      variant: AppButtonVariant.outline,
                    ),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _ImagePreview extends StatelessWidget {
  final String label;
  final String path;

  const _ImagePreview({required this.label, required this.path});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: context.textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
          ),
          textAlign: TextAlign.center,
        ),
        const Gap(AppSizes.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            child: Image.file(
              File(path),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}
