import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/chart/controllers/chart_controller.dart';

class ChartBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ChartController());
  }
}
