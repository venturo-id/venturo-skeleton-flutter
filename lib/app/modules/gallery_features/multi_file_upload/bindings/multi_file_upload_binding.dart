import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/multi_file_upload/controllers/multi_file_upload_controller.dart';

class MultiFileUploadBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MultiFileUploadController>(() => MultiFileUploadController());
  }
}
