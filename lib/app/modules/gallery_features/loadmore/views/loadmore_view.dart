import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/loadmore/controllers/loadmore_controller.dart';

class LoadmoreView extends GetView<LoadmoreController> {
  const LoadmoreView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Load more',
      body: Obx(
        () => RefreshIndicator(
          onRefresh: controller.refresh,
          child: ListView.builder(
            controller: controller.scrollController,
            itemCount: controller.items.length + 1,
            itemBuilder: (ctx, i) {
              if (i == controller.items.length) {
                return controller.hasMore.value
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: AppSizes.xxl),
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSizes.xxl,
                          horizontal: AppSizes.pagePadding,
                        ),
                        child: Center(
                          child: Text(
                            'No more items',
                            style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                          ),
                        ),
                      );
              }
              final item = controller.items[i];
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.primaryLight,
                  child: Text(
                    '${i + 1}',
                    style: Theme.of(ctx).textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                        ),
                  ),
                ),
                title: Text(item.title),
                subtitle: Text(item.subtitle),
              );
            },
          ),
        ),
      ),
    );
  }
}
