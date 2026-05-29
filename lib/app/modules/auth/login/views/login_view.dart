import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/core/utils/validators.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/inputs/app_text_field.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/auth/login/controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSizes.xl),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppSizes.maxContentWidth,
            ),
            child: Form(
              key: controller.formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Gap(AppSizes.huge),
                  const Icon(
                    Icons.bolt_rounded,
                    size: 56,
                    color: AppColors.primary,
                  ),
                  const Gap(AppSizes.lg),
                  Text(
                    AppStrings.signIn,
                    style: context.textTheme.displayLarge,
                  ),
                  const Gap(AppSizes.xs),
                  Text(
                    AppStrings.signInSubtitle,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Gap(AppSizes.huge),
                  AppTextField(
                    controller: controller.usernameController,
                    label: AppStrings.username,
                    hint: 'emilys',
                    prefixIcon: Icons.person_outline,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        Validators.required(v, field: AppStrings.username),
                  ),
                  const Gap(AppSizes.lg),
                  AppTextField(
                    controller: controller.passwordController,
                    label: AppStrings.password,
                    hint: '••••••••',
                    prefixIcon: Icons.lock_outline,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    validator: Validators.password,
                    onSubmitted: (_) => controller.submit(),
                  ),
                  const Gap(AppSizes.xl),
                  Obx(
                    () => AppButton(
                      label: AppStrings.signIn,
                      loading: controller.isBusy,
                      onPressed: controller.submit,
                    ),
                  ),
                  const Gap(AppSizes.lg),
                  _DemoCredentialsHint(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoCredentialsHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: AppColors.infoBg,
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: Text(
        'Demo account (dummyjson):\nusername: emilys  •  password: emilyspass',
        style: context.textTheme.bodySmall?.copyWith(color: AppColors.info),
      ),
    );
  }
}
