import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/swipe_actions/controllers/swipe_actions_controller.dart';
import 'package:venturo_skeleton/app/shared/services/haptic_service.dart';

class SwipeActionsView extends GetView<SwipeActionsController> {
  const SwipeActionsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Swipe actions',
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSizes.pagePadding),
            child: AppCard(
              color: AppColors.infoBg,
              padding: const EdgeInsets.all(AppSizes.md),
              child: Text(
                'Swipe right → reveals delete (tap or drag all the way). '
                'Swipe left → reveals Edit + Delete. '
                'Drag left all the way to trigger edit with strong vibration.',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.info,
                    ),
              ),
            ),
          ),
          Expanded(
            child: Obx(
              () => ListView.separated(
                itemCount: controller.tasks.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (ctx, i) {
                  final task = controller.tasks[i];
                  return _SwipeRow(task: task, controller: controller);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Owns a [SlidableController] so we can listen for action-pane changes and
/// fire a light haptic the moment the user reveals an action — without
/// hand-rolling gesture detection on top of [Slidable].
class _SwipeRow extends StatefulWidget {
  final TaskItem task;
  final SwipeActionsController controller;

  const _SwipeRow({required this.task, required this.controller});

  @override
  State<_SwipeRow> createState() => _SwipeRowState();
}

class _SwipeRowState extends State<_SwipeRow>
    with SingleTickerProviderStateMixin {
  late final SlidableController _slidable;
  final HapticService _haptic = Get.find<HapticService>();
  ActionPaneType _lastPane = ActionPaneType.none;

  @override
  void initState() {
    super.initState();
    _slidable = SlidableController(this);
    _slidable.actionPaneType.addListener(_onPaneChanged);
  }

  void _onPaneChanged() {
    final next = _slidable.actionPaneType.value;
    if (next != _lastPane && next != ActionPaneType.none) {
      _haptic.selection();
    }
    _lastPane = next;
  }

  @override
  void dispose() {
    _slidable.actionPaneType.removeListener(_onPaneChanged);
    _slidable.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    return Slidable(
      key: ValueKey(task.id),
      controller: _slidable,
      startActionPane: ActionPane(
        motion: const BehindMotion(),
        extentRatio: 0.25,
        dismissible: DismissiblePane(
          confirmDismiss: () async {
            _haptic.heavy();
            return true;
          },
          onDismissed: () => widget.controller.deleteTask(task.id),
        ),
        children: [
          SlidableAction(
            onPressed: (_) => widget.controller.quickDelete(task.id),
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.white,
            icon: Icons.delete_outline,
            label: 'Delete',
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        extentRatio: 0.6,
        dismissible: DismissiblePane(
          onDismissed: () => widget.controller.editTask(task.id),
        ),
        children: [
          SlidableAction(
            onPressed: (_) => widget.controller.editTask(task.id),
            backgroundColor: AppColors.info,
            foregroundColor: AppColors.white,
            icon: Icons.edit_outlined,
            label: 'Edit',
          ),
          SlidableAction(
            onPressed: (_) => widget.controller.deleteTask(task.id),
            backgroundColor: AppColors.danger,
            foregroundColor: AppColors.white,
            icon: Icons.delete_outline,
            label: 'Delete',
          ),
        ],
      ),
      child: ListTile(
        leading: Icon(
          task.done ? Icons.check_circle : Icons.radio_button_unchecked,
          color: task.done ? AppColors.success : AppColors.textSecondary,
        ),
        title: Text(task.title),
        subtitle: Text(task.done ? 'Done' : 'Pending'),
      ),
    );
  }
}
