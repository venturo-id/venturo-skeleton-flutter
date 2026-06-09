import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:super_drag_and_drop/super_drag_and_drop.dart';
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
              'Tap to pick from camera/gallery, or drag a screenshot from the iOS screenshot preview onto the dashed area below.',
              style: context.textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const Gap(AppSizes.lg),
            Obx(() => _DropZone(controller: controller)),
            const Gap(AppSizes.lg),
            Obx(() {
              final path = controller.imagePath.value;
              if (path == null) return const SizedBox.shrink();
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
                  const Gap(AppSizes.lg),
                ],
              );
            }),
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

class _DropZone extends StatelessWidget {
  final ImageUploadController controller;

  const _DropZone({required this.controller});

  @override
  Widget build(BuildContext context) {
    final hovering = controller.dropHover.value;
    return DropRegion(
      formats: Formats.standardFormats,
      hitTestBehavior: HitTestBehavior.opaque,
      onDropEnter: (_) => controller.dropHover.value = true,
      onDropLeave: (_) => controller.dropHover.value = false,
      onDropOver: (event) async {
        final item = event.session.items.firstOrNull;
        if (item?.canProvide(Formats.png) == true ||
            item?.canProvide(Formats.jpeg) == true) {
          return DropOperation.copy;
        }
        return DropOperation.none;
      },
      onPerformDrop: (event) async {
        controller.dropHover.value = false;
        for (final item in event.session.items) {
          final reader = item.dataReader;
          if (reader == null) continue;
          for (final format in [Formats.png, Formats.jpeg]) {
            if (reader.canProvide(format)) {
              reader.getFile(format, (file) async {
                final stream = file.getStream();
                final bytes = await stream.fold<List<int>>(
                  [],
                  (b, c) => b..addAll(c),
                );
                final ext = format == Formats.png ? 'png' : 'jpg';
                final path =
                    '${Directory.systemTemp.path}/dropped_${DateTime.now().millisecondsSinceEpoch}.$ext';
                await File(path).writeAsBytes(bytes);
                controller.setDroppedFile(path);
              });
              break;
            }
          }
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 180,
        decoration: BoxDecoration(
          color: hovering
              ? AppColors.primaryLight
              : AppColors.primary.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          border: Border.all(
            color: hovering ? AppColors.primary : AppColors.primary.withValues(alpha: 0.4),
            width: 2,
            strokeAlign: BorderSide.strokeAlignInside,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_upload_outlined,
                size: AppSizes.iconXl,
                color: hovering ? AppColors.primary : AppColors.textTertiary,
              ),
              const Gap(AppSizes.sm),
              Text(
                hovering ? 'Release to drop' : 'Drag & drop image here',
                style: context.textTheme.bodyMedium?.copyWith(
                  color: hovering ? AppColors.primary : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
