import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/qr_code/controllers/qr_code_controller.dart';

class QrCodeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => QrCodeController());
  }
}
