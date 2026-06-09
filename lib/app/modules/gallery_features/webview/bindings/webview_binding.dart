import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/webview/controllers/webview_controller.dart';

class WebviewBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<GalleryWebviewController>(() => GalleryWebviewController());
  }
}
