import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/floating_action_button/controllers/floating_action_button_controller.dart';

class FloatingActionButtonBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FloatingActionButtonController());
  }
}
