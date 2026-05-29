import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/controllers/gallery_controller.dart';

class GalleryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GalleryController>(() => GalleryController());
  }
}
