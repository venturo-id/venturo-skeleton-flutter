import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/floating_action_button/controllers/floating_action_button_controller.dart';

/// This screen uses [Scaffold] directly (not AdaptiveScaffold) because
/// FloatingActionButton is a Material/Android pattern. AdaptiveScaffold ignores
/// the floatingActionButton param on iOS by design — this demo intentionally
/// shows Android-style FAB variants.
class FloatingActionButtonView extends GetView<FloatingActionButtonController> {
  const FloatingActionButtonView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Floating action button'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _InfoBanner(),
              const Gap(AppSizes.lg),
              const SectionHeader(title: 'Standard FAB'),
              const Gap(AppSizes.sm),
              const Text(
                'A primary FAB (bottom-right) increments the counter below.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const Gap(AppSizes.sm),
              Obx(
                () => Text(
                  'Count: ${controller.counter.value}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const Gap(AppSizes.xxxl),
              const SectionHeader(title: 'Extended FAB'),
              const Gap(AppSizes.sm),
              const Text(
                'An extended FAB combines an icon with a text label.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const Gap(AppSizes.md),
              Center(
                child: FloatingActionButton.extended(
                  heroTag: 'extended',
                  onPressed: () => AppSnackbar.info('Shared!'),
                  icon: const Icon(Icons.share),
                  label: const Text('Share'),
                ),
              ),
              const Gap(AppSizes.xxxl),
              const SectionHeader(title: 'Mini FAB'),
              const Gap(AppSizes.sm),
              const Text(
                'A small FAB for compact surfaces.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const Gap(AppSizes.md),
              Center(
                child: FloatingActionButton.small(
                  heroTag: 'mini',
                  onPressed: () => AppSnackbar.info('Mini FAB tapped'),
                  child: const Icon(Icons.add),
                ),
              ),
              const Gap(AppSizes.xxxl),
              const SectionHeader(title: 'Speed dial'),
              const Gap(AppSizes.sm),
              const Text(
                'Tap the button below to expand child actions.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13),
              ),
              const Gap(AppSizes.lg),
              Obx(() => _SpeedDial(controller: controller)),
              const Gap(AppSizes.xxxl),
            ],
          ),
        ),
      ),
      floatingActionButton: Obx(
        () => FloatingActionButton(
          heroTag: 'primary',
          onPressed: controller.increment,
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        border: Border.all(color: AppColors.info),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline,
            size: AppSizes.iconSm,
            color: AppColors.info,
          ),
          Gap(AppSizes.sm),
          Expanded(
            child: Text(
              'This screen uses a raw Material Scaffold intentionally. '
              'AdaptiveScaffold ignores floatingActionButton on iOS — '
              'FABs are an Android pattern. Put primary actions in the '
              'AppBar actions list for iOS.',
              style: TextStyle(fontSize: 12, color: AppColors.info),
            ),
          ),
        ],
      ),
    );
  }
}

class _SpeedDial extends StatelessWidget {
  final FloatingActionButtonController controller;

  const _SpeedDial({required this.controller});

  @override
  Widget build(BuildContext context) {
    final open = controller.speedDialOpen.value;
    return SizedBox(
      height: open ? 220 : 72,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          AnimatedOpacity(
            opacity: open ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _MiniDialButton(
                  icon: Icons.camera_alt,
                  label: 'Camera',
                  offsetIndex: 3,
                  visible: open,
                  onPressed: () => AppSnackbar.info('Camera selected'),
                ),
                const Gap(AppSizes.sm),
                _MiniDialButton(
                  icon: Icons.image,
                  label: 'Image',
                  offsetIndex: 2,
                  visible: open,
                  onPressed: () => AppSnackbar.info('Image selected'),
                ),
                const Gap(AppSizes.sm),
                _MiniDialButton(
                  icon: Icons.attach_file,
                  label: 'File',
                  offsetIndex: 1,
                  visible: open,
                  onPressed: () => AppSnackbar.info('File selected'),
                ),
                const Gap(AppSizes.sm),
              ],
            ),
          ),
          FloatingActionButton(
            heroTag: 'speed_dial_main',
            onPressed: controller.toggleSpeedDial,
            backgroundColor: AppColors.primary,
            child: AnimatedRotation(
              turns: open ? 0.125 : 0,
              duration: const Duration(milliseconds: 200),
              child: const Icon(Icons.add, color: AppColors.white),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniDialButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final int offsetIndex;
  final bool visible;
  final VoidCallback onPressed;

  const _MiniDialButton({
    required this.icon,
    required this.label,
    required this.offsetIndex,
    required this.visible,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: Duration(milliseconds: 150 + offsetIndex * 40),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Material(
            color: AppColors.surface,
            elevation: 1,
            borderRadius: BorderRadius.circular(AppSizes.radiusSm),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.sm,
                vertical: AppSizes.xs,
              ),
              child: Text(
                label,
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ),
          const Gap(AppSizes.sm),
          FloatingActionButton.small(
            heroTag: 'dial_$label',
            onPressed: onPressed,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.primary,
            elevation: 2,
            child: Icon(icon, size: AppSizes.iconSm),
          ),
        ],
      ),
    );
  }
}
