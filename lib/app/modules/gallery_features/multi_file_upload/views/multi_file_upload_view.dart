import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/multi_file_upload/controllers/multi_file_upload_controller.dart';

class MultiFileUploadView extends GetView<MultiFileUploadController> {
  const MultiFileUploadView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Multi-file upload',
      body: Padding(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppButton(
              label: 'Pick files',
              icon: Icons.attach_file,
              onPressed: controller.pickFiles,
            ),
            const Gap(AppSizes.lg),
            Expanded(
              child: Obx(() {
                if (controller.files.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.folder_open_outlined,
                          size: AppSizes.iconXl,
                          color: AppColors.textTertiary,
                        ),
                        const Gap(AppSizes.sm),
                        Text(
                          'No files selected',
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const Gap(AppSizes.xs),
                        Text(
                          'Tap "Pick files" to choose files to upload.',
                          style: context.textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: controller.files.length,
                  separatorBuilder: (_, __) => const Gap(AppSizes.sm),
                  itemBuilder: (context, index) {
                    final file = controller.files[index];
                    return _FileRow(
                      file: file,
                      onDelete: () => controller.removeFile(index),
                      controller: controller,
                    );
                  },
                );
              }),
            ),
            const Gap(AppSizes.lg),
            Obx(
              () => AppButton(
                label: 'Upload',
                icon: Icons.cloud_upload_outlined,
                loading: controller.uploading.value,
                onPressed: controller.files.isEmpty
                    ? null
                    : controller.simulateUpload,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FileRow extends StatelessWidget {
  final PickedFileInfo file;
  final VoidCallback onDelete;
  final MultiFileUploadController controller;

  const _FileRow({
    required this.file,
    required this.onDelete,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(
            file.isImage ? Icons.image_outlined : Icons.insert_drive_file_outlined,
            size: AppSizes.iconMd,
            color: file.isImage ? AppColors.primary : AppColors.textSecondary,
          ),
          const Gap(AppSizes.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.name,
                  style: context.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  controller.fmtBytes(file.sizeBytes),
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.danger),
            onPressed: onDelete,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }
}
