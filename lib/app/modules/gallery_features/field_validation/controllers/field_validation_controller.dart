import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class FieldValidationController extends BaseController {
  final formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmController = TextEditingController();

  final RxString lastSummary = ''.obs;

  @override
  void onClose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    confirmController.dispose();
    super.onClose();
  }

  void submit() {
    if (formKey.currentState?.validate() ?? false) {
      lastSummary.value =
          'Hi ${nameController.text.trim()}, we\'ll email ${emailController.text.trim()}';
      AppSnackbar.success('Form submitted');
    }
  }
}
