import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/extensions/string_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/utils/formatters.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/buttons/app_button.dart';
import 'package:venturo_skeleton/app/global_widgets/images/app_network_image.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_chip.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/modules/product_detail/controllers/product_detail_controller.dart';

class ProductDetailView extends GetView<ProductDetailController> {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final product = controller.product;

    return AdaptiveScaffold(
      title: 'Details',
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: AppNetworkImage(
                      url: product.images.isNotEmpty
                          ? product.images.first
                          : product.thumbnail,
                      width: double.infinity,
                      height: 260,
                      radius: AppSizes.radiusLg,
                    ),
                  ),
                  const Gap(AppSizes.lg),
                  AppChip(label: product.category.titleizeSlug),
                  const Gap(AppSizes.md),
                  Text(product.title, style: context.textTheme.headlineMedium),
                  const Gap(AppSizes.sm),
                  Row(
                    children: [
                      Icon(
                        AdaptiveIcons.star,
                        size: AppSizes.iconSm,
                        color: AppColors.warning,
                      ),
                      const Gap(AppSizes.xs),
                      Text(
                        '${product.rating.toStringAsFixed(1)}  •  ',
                        style: context.textTheme.bodyMedium,
                      ),
                      Text(
                        product.inStock
                            ? '${product.stock} in stock'
                            : 'Out of stock',
                        style: context.textTheme.bodyMedium?.copyWith(
                          color: product.inStock
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ),
                    ],
                  ),
                  const Gap(AppSizes.lg),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        Formatters.currency(product.discountedPrice),
                        style: context.textTheme.displayLarge?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                      const Gap(AppSizes.sm),
                      if (product.hasDiscount)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            Formatters.currency(product.price),
                            style: context.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textTertiary,
                              decoration: TextDecoration.lineThrough,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const Gap(AppSizes.xl),
                  Text('Description', style: context.textTheme.titleMedium),
                  const Gap(AppSizes.sm),
                  Text(
                    product.description,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(AppSizes.lg),
              child: AppButton(
                label: 'Add to cart',
                icon: AdaptiveIcons.bag,
                onPressed: product.inStock ? controller.addToCart : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
