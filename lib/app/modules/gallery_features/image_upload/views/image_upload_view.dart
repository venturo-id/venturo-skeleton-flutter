import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_upload/controllers/image_upload_controller.dart';

class ImageUploadView extends GetView<ImageUploadController> {
  const ImageUploadView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Image upload',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Pick an image from the device camera or gallery.',
              style: context.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Gap(AppSizes.lg),
            Obx(() {
              final path = controller.imagePath.value;
              if (path == null) {
                return const _EmptyPreview();
              }
              return Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    child: Image.file(
                      File(path),
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const Gap(AppSizes.sm),
                  AppButton(
                    label: 'Clear',
                    onPressed: controller.clear,
                    variant: AppButtonVariant.outline,
                  ),
                ],
              );
            }),
            const Gap(AppSizes.lg),
            Row(
              children: [
                Expanded(
                  child: AppButton(
                    label: 'Camera',
                    icon: Icons.camera_alt_outlined,
                    onPressed: controller.pickFromCamera,
                  ),
                ),
                const Gap(AppSizes.md),
                Expanded(
                  child: AppButton(
                    label: 'Gallery',
                    icon: Icons.photo_library_outlined,
                    onPressed: controller.pickFromGallery,
                    variant: AppButtonVariant.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyPreview extends StatelessWidget {
  const _EmptyPreview();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.4),
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_upload_outlined,
              size: AppSizes.iconXl,
              color: AppColors.textTertiary,
            ),
            const Gap(AppSizes.sm),
            Text(
              'No image selected',
              style: context.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
