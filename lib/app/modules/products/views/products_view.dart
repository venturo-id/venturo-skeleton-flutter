import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_loader.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_refresh.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/states/app_state_view.dart';
import 'package:venturo_skeleton/app/modules/products/controllers/products_controller.dart';
import 'package:venturo_skeleton/app/modules/products/views/widgets/product_card.dart';
import 'package:venturo_skeleton/app/modules/products/views/widgets/product_list_skeleton.dart';
import 'package:venturo_skeleton/app/modules/products/views/widgets/products_filter_bar.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

class ProductsView extends GetView<ProductsController> {
  const ProductsView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Products',
      body: Column(
        children: [
          ProductsFilterBar(controller: controller),
          Expanded(
            child: Obx(
              () => AppStateView(
                status: controller.status.value,
                errorMessage: controller.errorMessage.value,
                onRetry: controller.loadProducts,
                loadingWidget: const ProductListSkeleton(),
                emptyTitle: 'No products found',
                emptyMessage: 'Try adjusting your search or filters.',
                builder: _buildList,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    final items = controller.visibleProducts;
    return AdaptiveRefresh(
      onRefresh: controller.refresh,
      child: ListView.separated(
        controller: controller.scrollController,
        padding: const EdgeInsets.all(AppSizes.lg),
        itemCount: items.length + 1,
        separatorBuilder: (_, __) => const Gap(AppSizes.md),
        itemBuilder: (context, index) {
          if (index == items.length) return const _PaginationFooter();
          final product = items[index];
          return ProductCard(
            product: product,
            onTap: () => Get.toNamed(Routes.productDetail, arguments: product),
          );
        },
      ),
    );
  }
}

class _PaginationFooter extends StatelessWidget {
  const _PaginationFooter();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductsController>();
    return Obx(
      () => controller.isLoadingMore.value
          ? const Padding(
              padding: EdgeInsets.all(AppSizes.lg),
              child: Center(child: AdaptiveLoader()),
            )
          : const SizedBox.shrink(),
    );
  }
}
