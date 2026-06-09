// Google sign-in needs GoogleService-Info.plist (iOS) and SHA-1 fingerprint
// (Android). Sign in with Apple requires the capability enabled in Xcode.
// Biometric works on real devices only. See docs/SECURITY.md.
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_switch.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/section_header.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/social_auth/controllers/social_auth_controller.dart';

class SocialAuthView extends GetView<SocialAuthController> {
  const SocialAuthView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Social & biometric auth',
      body: ListView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        children: [
          const SectionHeader(title: 'Sign in'),
          const Gap(AppSizes.md),
          AppButton(
            label: 'Sign in with Google',
            variant: AppButtonVariant.outline,
            icon: Icons.g_mobiledata,
            onPressed: controller.signInWithGoogle,
          ),
          const Gap(AppSizes.sm),
          _AppleSignInButton(onPressed: controller.signInWithApple),
          const Gap(AppSizes.sm),
          AppButton(
            label: 'Authenticate with biometric',
            variant: AppButtonVariant.outline,
            icon: Icons.fingerprint,
            onPressed: controller.authenticateBiometric,
          ),
          const Gap(AppSizes.xxl),
          const SectionHeader(title: 'Current user'),
          const Gap(AppSizes.md),
          Obx(() {
            final user = controller.currentUser.value;
            final provider = controller.lastProvider.value;
            if (user == null) {
              return Text(
                'Not signed in',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(user, style: Theme.of(context).textTheme.bodyLarge),
                if (provider != null) ...[
                  const Gap(AppSizes.xs),
                  Text(
                    'via $provider',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
                const Gap(AppSizes.md),
                AppButton(
                  label: 'Sign out',
                  variant: AppButtonVariant.danger,
                  onPressed: controller.signOut,
                ),
              ],
            );
          }),
          const Gap(AppSizes.xxl),
          const SectionHeader(title: 'Biometric lock'),
          const Gap(AppSizes.md),
          Obx(() {
            final supported = controller.biometricSupported.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Enable biometric lock',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                    AdaptiveSwitch(
                      value: controller.biometricEnabled.value,
                      onChanged: supported ? controller.toggleBiometric : null,
                    ),
                  ],
                ),
                if (!supported) ...[
                  const Gap(AppSizes.xs),
                  Text(
                    'Biometrics not available on this device.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ],
            );
          }),
          const Gap(AppSizes.xxl),
        ],
      ),
    );
  }
}

class _AppleSignInButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _AppleSignInButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: Material(
        color: AppColors.black,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.apple, color: AppColors.white, size: AppSizes.iconMd),
              const Gap(AppSizes.sm),
              Text(
                'Sign in with Apple',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.white,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
