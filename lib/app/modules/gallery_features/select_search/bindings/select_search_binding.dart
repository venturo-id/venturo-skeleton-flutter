import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/select_search/controllers/select_search_controller.dart';

class SelectSearchBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => SelectSearchController());
  }
}
