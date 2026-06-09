import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/utils/validators.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/inputs/app_text_field.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/field_validation/controllers/field_validation_controller.dart';

class FieldValidationView extends GetView<FieldValidationController> {
  const FieldValidationView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Field validation',
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.lg),
        child: Form(
          key: controller.formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                controller: controller.nameController,
                label: 'Full name',
                hint: 'Enter your full name',
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.compose([
                  Validators.required,
                  (v) => Validators.minLength(v, 2, field: 'Full name'),
                ]),
              ),
              const Gap(AppSizes.lg),
              AppTextField(
                controller: controller.emailController,
                label: 'Email',
                hint: 'Enter your email address',
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                validator: Validators.email,
              ),
              const Gap(AppSizes.lg),
              AppTextField(
                controller: controller.phoneController,
                label: 'Phone (Indonesian)',
                hint: '+62812345678 or 0812345678',
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Phone is required';
                  }
                  final ok = RegExp(
                    r'^(\+62|0)8[0-9]{8,12}$',
                  ).hasMatch(value.trim());
                  return ok
                      ? null
                      : 'Enter a valid Indonesian mobile number';
                },
              ),
              const Gap(AppSizes.lg),
              AppTextField(
                controller: controller.passwordController,
                label: 'Password',
                hint: 'At least 6 characters',
                obscureText: true,
                prefixIcon: Icons.lock_outline,
                textInputAction: TextInputAction.next,
                validator: Validators.password,
              ),
              const Gap(AppSizes.lg),
              AppTextField(
                controller: controller.confirmController,
                label: 'Confirm password',
                hint: 'Re-enter your password',
                obscureText: true,
                prefixIcon: Icons.lock_outline,
                textInputAction: TextInputAction.done,
                validator: Validators.compose([
                  Validators.required,
                  Validators.match(
                    () => controller.passwordController.text,
                    message: 'Passwords do not match',
                  ),
                ]),
              ),
              const Gap(AppSizes.xxl),
              AppButton(
                label: 'Submit',
                onPressed: controller.submit,
              ),
              const Gap(AppSizes.lg),
              Obx(() {
                final summary = controller.lastSummary.value;
                if (summary.isEmpty) return const SizedBox.shrink();
                return Container(
                  padding: const EdgeInsets.all(AppSizes.md),
                  decoration: BoxDecoration(
                    color: AppColors.successBg,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(color: AppColors.success),
                  ),
                  child: Text(
                    summary,
                    style: const TextStyle(color: AppColors.success),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
