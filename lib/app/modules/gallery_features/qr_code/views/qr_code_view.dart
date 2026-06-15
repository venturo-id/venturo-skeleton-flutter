import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_segmented_control.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/inputs/app_text_field.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/qr_code/controllers/qr_code_controller.dart';

class QrCodeView extends GetView<QrCodeController> {
  const QrCodeView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'QR code',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Obx(
              () => AdaptiveSegmentedControl<bool>(
                values: const {false: 'Generator', true: 'Scanner'},
                selected: controller.isScanning.value,
                onChanged: (value) => controller.isScanning.value = value,
              ),
            ),
            const Gap(AppSizes.lg),
            Obx(
              () => controller.isScanning.value
                  ? const _ScannerSection()
                  : const _GeneratorSection(),
            ),
          ],
        ),
      ),
    );
  }
}

class _GeneratorSection extends StatelessWidget {
  const _GeneratorSection();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<QrCodeController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Generate'),
        const Gap(AppSizes.md),
        AppTextField(
          controller: controller.inputController,
          label: 'Text or URL',
          hint: 'https://example.com',
          prefixIcon: Icons.link_outlined,
          onSubmitted: (_) => controller.generate(),
        ),
        const Gap(AppSizes.md),
        AppButton(
          label: 'Generate',
          icon: Icons.qr_code_2_outlined,
          onPressed: controller.generate,
        ),
        const Gap(AppSizes.xl),
        Center(
          child: Container(
            padding: const EdgeInsets.all(AppSizes.lg),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusLg),
              border: Border.all(color: AppColors.border),
            ),
            child: Obx(
              () => QrImageView(
                data: controller.qrData.value,
                size: 200,
                backgroundColor: AppColors.white,
                eyeStyle: const QrEyeStyle(
                  eyeShape: QrEyeShape.square,
                  color: AppColors.black,
                ),
                dataModuleStyle: const QrDataModuleStyle(
                  dataModuleShape: QrDataModuleShape.square,
                  color: AppColors.black,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ScannerSection extends StatelessWidget {
  const _ScannerSection();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<QrCodeController>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader(title: 'Scan'),
        const Gap(AppSizes.md),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppSizes.radiusLg),
          child: SizedBox(
            height: 300,
            width: double.infinity,
            child: MobileScanner(onDetect: controller.onDetect),
          ),
        ),
        const Gap(AppSizes.lg),
        Obx(() {
          final value = controller.scannedValue.value;
          if (value == null) {
            return AppCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.qr_code_scanner_outlined,
                    size: AppSizes.iconMd,
                    color: AppColors.textTertiary,
                  ),
                  const Gap(AppSizes.md),
                  Expanded(
                    child: Text(
                      'Point the camera at a QR code',
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }
          return AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Latest scan', style: context.textTheme.labelLarge),
                const Gap(AppSizes.sm),
                Text(value, style: context.textTheme.bodyMedium),
                const Gap(AppSizes.lg),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'Copy',
                        icon: Icons.copy_outlined,
                        size: AppButtonSize.small,
                        onPressed: controller.copyScanned,
                      ),
                    ),
                    const Gap(AppSizes.md),
                    Expanded(
                      child: AppButton(
                        label: 'Clear',
                        icon: Icons.close,
                        size: AppButtonSize.small,
                        variant: AppButtonVariant.outline,
                        onPressed: controller.clearScanned,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
