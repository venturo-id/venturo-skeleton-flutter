import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/controllers/feature_gallery_controller.dart';

class FeatureGalleryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FeatureGalleryController());
  }
}
