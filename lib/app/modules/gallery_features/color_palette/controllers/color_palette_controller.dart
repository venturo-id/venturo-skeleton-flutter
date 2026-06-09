import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';
import 'package:venturo_skeleton/app/shared/services/theme_preset_service.dart';

class ColorPaletteController extends BaseController {
  final ThemePresetService themeService = Get.find<ThemePresetService>();

  Future<void> selectPreset(String id) async {
    await themeService.select(id);
    AppSnackbar.success('palette.applied'.tr);
  }
}
