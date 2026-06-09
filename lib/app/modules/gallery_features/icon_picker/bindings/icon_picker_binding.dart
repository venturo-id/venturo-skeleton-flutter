import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/icon_picker/controllers/icon_picker_controller.dart';

class IconPickerBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => IconPickerController());
  }
}
