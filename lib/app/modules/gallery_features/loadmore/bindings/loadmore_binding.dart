import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/loadmore/controllers/loadmore_controller.dart';

class LoadmoreBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => LoadmoreController());
  }
}
