import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/i18n/controllers/i18n_controller.dart';

class I18nBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => I18nController());
  }
}
