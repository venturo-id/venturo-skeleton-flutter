import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/image_upload/controllers/image_upload_controller.dart';

class ImageUploadBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ImageUploadController>(() => ImageUploadController());
  }
}
