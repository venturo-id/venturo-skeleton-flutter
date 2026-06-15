import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/cached_image/controllers/cached_image_controller.dart';

class CachedImageBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => CachedImageController());
  }
}
