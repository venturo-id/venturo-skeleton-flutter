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
              _SpeedDial(controller: controller),
              const Gap(AppSizes.xxxl),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'primary',
        onPressed: controller.increment,
        child: const Icon(Icons.add),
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

  static const _items = <_DialItem>[
    _DialItem(icon: Icons.camera_alt, label: 'Camera'),
    _DialItem(icon: Icons.image, label: 'Image'),
    _DialItem(icon: Icons.attach_file, label: 'File'),
  ];

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final open = controller.speedDialOpen.value;
      // One animated value drives every child — scale, slide, and fade move
      // together so nothing snaps. Reverse curve on close gives a tight pop-in.
      return TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: open ? 1 : 0),
        duration: const Duration(milliseconds: 260),
        curve: open ? Curves.easeOutBack : Curves.easeInCubic,
        builder: (context, t, child) {
          return SizedBox(
            // Reserve enough room for the fully-expanded stack so layout never
            // snaps. Height stays constant; children fade/translate in place.
            height: 240,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                for (int i = 0; i < _items.length; i++)
                  _MiniDialButton(
                    item: _items[i],
                    progress: t,
                    indexFromBottom: _items.length - i,
                    onPressed: () =>
                        AppSnackbar.info('${_items[i].label} selected'),
                  ),
                FloatingActionButton(
                  heroTag: 'speed_dial_main',
                  onPressed: controller.toggleSpeedDial,
                  backgroundColor: AppColors.primary,
                  child: Transform.rotate(
                    angle: t * 0.785, // 45°
                    child: const Icon(Icons.add, color: AppColors.white),
                  ),
                ),
              ],
            ),
          );
        },
      );
    });
  }
}

class _DialItem {
  final IconData icon;
  final String label;
  const _DialItem({required this.icon, required this.label});
}

class _MiniDialButton extends StatelessWidget {
  final _DialItem item;
  final double progress;
  final int indexFromBottom;
  final VoidCallback onPressed;

  const _MiniDialButton({
    required this.item,
    required this.progress,
    required this.indexFromBottom,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    // Each row's resting position is ~52px above the previous one. Multiply by
    // (1 - progress) so they slide down into the main FAB when closing.
    const rowSpacing = 56.0;
    final restingOffset = indexFromBottom * rowSpacing;
    final dy = restingOffset * progress;
    // Stagger fade so the top row finishes last on open and first on close.
    final fade = ((progress * (indexFromBottom + 1)) - indexFromBottom * 0.25)
        .clamp(0.0, 1.0);

    return IgnorePointer(
      ignoring: progress < 0.5,
      child: Transform.translate(
        offset: Offset(0, -dy),
        child: Opacity(
          opacity: fade,
          child: Transform.scale(
            scale: 0.6 + 0.4 * fade,
            alignment: Alignment.centerRight,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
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
                      item.label,
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ),
                const Gap(AppSizes.sm),
                FloatingActionButton.small(
                  heroTag: 'dial_${item.label}',
                  onPressed: onPressed,
                  backgroundColor: AppColors.surface,
                  foregroundColor: AppColors.primary,
                  elevation: 2,
                  child: Icon(item.icon, size: AppSizes.iconSm),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
