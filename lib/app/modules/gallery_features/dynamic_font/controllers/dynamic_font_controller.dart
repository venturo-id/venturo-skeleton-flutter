import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/shared/services/typography_service.dart';

class DynamicFontController extends BaseController {
  final TypographyService typographyService = Get.find<TypographyService>();

  Future<void> setFamily(String id) async {
    await typographyService.setFamily(id);
  }

  Future<void> setScale(double v) async {
    await typographyService.setScale(v);
  }
}
