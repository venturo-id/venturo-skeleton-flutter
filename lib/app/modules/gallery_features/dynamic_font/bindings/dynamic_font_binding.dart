import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/dynamic_font/controllers/dynamic_font_controller.dart';

class DynamicFontBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => DynamicFontController());
  }
}
