import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/swipe_actions/controllers/swipe_actions_controller.dart';

class SwipeActionsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SwipeActionsController());
  }
}
