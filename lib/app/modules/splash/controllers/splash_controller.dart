import 'package:get/get.dart';
import 'package:venturo_skeleton/app/shared/repositories/auth_repository.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

class SplashController extends GetxController {
  final AuthRepository _authRepository = Get.find();

  @override
  void onReady() {
    super.onReady();
    _decideStartDestination();
  }

  Future<void> _decideStartDestination() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (_authRepository.isLoggedIn) {
      Get.offAllNamed(Routes.home);
    } else {
      Get.offAllNamed(Routes.login);
    }
  }
}
