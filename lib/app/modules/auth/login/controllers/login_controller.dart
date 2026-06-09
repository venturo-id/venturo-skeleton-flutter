import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/shared/repositories/auth_repository.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

class LoginController extends BaseController {
  final AuthRepository _authRepository = Get.find();

  final formKey = GlobalKey<FormState>();
  // Pre-filled with dummyjson demo credentials so the skeleton runs instantly.
  final usernameController = TextEditingController(text: 'emilys');
  final passwordController = TextEditingController(text: 'emilyspass');

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  Future<void> submit() async {
    if (!(formKey.currentState?.validate() ?? false)) return;
    Get.focusScope?.unfocus();

    await runAction(
      () => _authRepository.login(
        username: usernameController.text.trim(),
        password: passwordController.text,
      ),
      onSuccess: (user) {
        AppSnackbar.success('Welcome back, ${user.firstName}!');
        Get.offAllNamed(Routes.home);
      },
      onError: (error) => AppSnackbar.error(error.message),
    );
  }
}
