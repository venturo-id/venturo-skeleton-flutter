import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/social_auth/controllers/social_auth_controller.dart';

class SocialAuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SocialAuthController());
  }
}
