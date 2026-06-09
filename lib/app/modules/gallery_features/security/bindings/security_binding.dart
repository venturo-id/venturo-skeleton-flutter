import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/security/controllers/security_controller.dart';

class SecurityBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SecurityController());
  }
}
