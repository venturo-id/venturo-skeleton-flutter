import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/shared/services/locale_service.dart';

class I18nController extends BaseController {
  final LocaleService localeService = Get.find<LocaleService>();

  Future<void> setLocale(String code) async {
    await localeService.setLocale(code);
  }
}
