import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/color_palette/controllers/color_palette_controller.dart';

class ColorPaletteBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ColorPaletteController());
  }
}
