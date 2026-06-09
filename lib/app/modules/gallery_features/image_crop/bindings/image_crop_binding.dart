import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_crop/controllers/image_crop_controller.dart';

class ImageCropBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImageCropController>(() => ImageCropController());
  }
}
