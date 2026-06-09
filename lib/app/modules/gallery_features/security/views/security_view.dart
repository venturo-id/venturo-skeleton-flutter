import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_switch.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/security/controllers/security_controller.dart';

class SecurityView extends GetView<SecurityController> {
  const SecurityView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Security',
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          AppCard(
            color: AppColors.infoBg,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppColors.info,
                  size: AppSizes.iconMd,
                ),
                const Gap(AppSizes.sm),
                Expanded(
                  child: Text(
                    'This screen is a demo wiring guide. Toggles show intent '
                    'only — they do not enforce real security on their own. '
                    'Follow the docs/SECURITY.md checklist to enable real guards.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.info,
                        ),
                  ),
                ),
              ],
            ),
          ),
          const Gap(AppSizes.xxl),
          const SectionHeader(title: 'Screen capture'),
          const Gap(AppSizes.md),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: Text(
                    'Block screen capture / recording',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                AdaptiveSwitch(
                  value: controller.screenCaptureBlocked.value,
                  onChanged: controller.toggleScreenCapture,
                ),
              ],
            ),
          ),
          const Gap(AppSizes.xxl),
          const SectionHeader(title: 'App lock on resume'),
          const Gap(AppSizes.md),
          Obx(
            () => Row(
              children: [
                Expanded(
                  child: Text(
                    'Require biometric when app resumes',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
                AdaptiveSwitch(
                  value: controller.appLockEnabled.value,
                  onChanged: controller.toggleAppLock,
                ),
              ],
            ),
          ),
          const Gap(AppSizes.xxl),
          const SectionHeader(title: 'Runtime checks'),
          const Gap(AppSizes.md),
          _CheckRow(
            label: 'Release build / obfuscation',
            value: controller.obfuscationActive,
          ),
          const Gap(AppSizes.sm),
          Obx(
            () => _CheckRow(
              label: 'Jailbreak / root',
              value: !controller.jailbreakDetected.value,
              trueLabel: 'Safe',
              falseLabel: 'Detected',
              trueIcon: '✅',
              falseIcon: '⚠️',
            ),
          ),
          const Gap(AppSizes.sm),
          AppButton(
            label: 'Run check',
            variant: AppButtonVariant.outline,
            onPressed: controller.runJailbreakCheck,
            expand: false,
          ),
          const Gap(AppSizes.xxl),
          const SectionHeader(title: 'Where to wire this up'),
          const Gap(AppSizes.md),
          const AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _BulletItem(
                  'See docs/SECURITY.md for the full security checklist.',
                ),
                _BulletItem(
                  'Certificate pinning is already wired in '
                  'lib/app/core/network/certificate_pinning.dart.',
                ),
                _BulletItem(
                  'Auth tokens / secrets must live in SecureStorageService '
                  '(Keychain / Keystore) — never in GetStorage.',
                ),
                _BulletItem(
                  'TODO: Add flutter_window_manager and call '
                  'FlutterWindowManager.addFlags(FLAG_SECURE) to block screenshots.',
                ),
                _BulletItem(
                  'TODO: Add flutter_jailbreak_detection and check on app start.',
                ),
              ],
            ),
          ),
          const Gap(AppSizes.xxl),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  final String label;
  final bool value;
  final String trueLabel;
  final String falseLabel;
  final String trueIcon;
  final String falseIcon;

  const _CheckRow({
    required this.label,
    required this.value,
    this.trueLabel = 'Active',
    this.falseLabel = 'Inactive',
    this.trueIcon = '✅',
    this.falseIcon = '❌',
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(value ? trueIcon : falseIcon),
        const Gap(AppSizes.sm),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
        ),
        Text(
          value ? trueLabel : falseLabel,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: value ? AppColors.success : AppColors.danger,
              ),
        ),
      ],
    );
  }
}

class _BulletItem extends StatelessWidget {
  final String text;
  const _BulletItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '• ',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
