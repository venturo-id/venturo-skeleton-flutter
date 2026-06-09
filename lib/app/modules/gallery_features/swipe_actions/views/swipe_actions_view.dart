import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/swipe_actions/controllers/swipe_actions_controller.dart';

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
                'Swipe right → quick delete. '
                'Swipe left → reveals Edit + Delete. '
                'Drag left all the way to trigger edit with vibration.',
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
                  return Slidable(
                    key: ValueKey(task.id),
                    startActionPane: ActionPane(
                      motion: const BehindMotion(),
                      extentRatio: 0.25,
                      children: [
                        SlidableAction(
                          onPressed: (_) =>
                              controller.quickDelete(task.id),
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
                        onDismissed: () => controller.editTask(task.id),
                      ),
                      children: [
                        SlidableAction(
                          onPressed: (_) => controller.editTask(task.id),
                          backgroundColor: AppColors.info,
                          foregroundColor: AppColors.white,
                          icon: Icons.edit_outlined,
                          label: 'Edit',
                        ),
                        SlidableAction(
                          onPressed: (_) => controller.deleteTask(task.id),
                          backgroundColor: AppColors.danger,
                          foregroundColor: AppColors.white,
                          icon: Icons.delete_outline,
                          label: 'Delete',
                        ),
                      ],
                    ),
                    child: ListTile(
                      leading: Icon(
                        task.done
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color:
                            task.done ? AppColors.success : AppColors.textSecondary,
                      ),
                      title: Text(task.title),
                      subtitle: Text(task.done ? 'Done' : 'Pending'),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
