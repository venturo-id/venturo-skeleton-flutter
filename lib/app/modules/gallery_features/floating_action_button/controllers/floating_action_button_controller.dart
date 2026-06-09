import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';

class FloatingActionButtonController extends BaseController {
  final RxInt counter = 0.obs;
  final RxBool speedDialOpen = false.obs;

  void increment() => counter.value++;

  void decrement() {
    if (counter.value > 0) counter.value--;
  }

  void toggleSpeedDial() => speedDialOpen.value = !speedDialOpen.value;
}
