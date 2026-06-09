import 'package:get/get.dart';
import 'package:vibration/vibration.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class TaskItem {
  final int id;
  final String title;
  final bool done;
  const TaskItem({required this.id, required this.title, required this.done});
  TaskItem copyWith({bool? done}) =>
      TaskItem(id: id, title: title, done: done ?? this.done);
}

class SwipeActionsController extends BaseController {
  final RxList<TaskItem> tasks = <TaskItem>[].obs;
  final RxBool _hasVibrator = false.obs;

  @override
  void onInit() {
    super.onInit();
    tasks.assignAll(
      List.generate(
        12,
        (i) => TaskItem(
          id: i + 1,
          title: 'Task ${i + 1}',
          done: i % 3 == 0,
        ),
      ),
    );
    _initVibrator();
  }

  Future<void> _initVibrator() async {
    final result = await Vibration.hasVibrator();
    _hasVibrator.value = result == true;
  }

  void deleteTask(int id) {
    tasks.removeWhere((t) => t.id == id);
    AppSnackbar.success('Task #$id deleted');
  }

  void editTask(int id) {
    if (_hasVibrator.value) {
      Vibration.vibrate(duration: 400);
    }
    AppSnackbar.info('Editing #$id');
  }

  void quickDelete(int id) {
    if (_hasVibrator.value) {
      Vibration.vibrate(duration: 80);
    }
    deleteTask(id);
  }
}
