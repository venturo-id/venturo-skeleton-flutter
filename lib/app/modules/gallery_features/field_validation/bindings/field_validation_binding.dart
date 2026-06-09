import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/field_validation/controllers/field_validation_controller.dart';

class FieldValidationBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => FieldValidationController());
  }
}
