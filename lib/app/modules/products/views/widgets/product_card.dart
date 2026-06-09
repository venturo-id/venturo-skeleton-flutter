import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/extensions/context_ext.dart';
import 'package:venturo_skeleton/app/core/extensions/string_ext.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/utils/formatters.dart';
import 'package:venturo_skeleton/app/shared/models/product_model.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_icons.dart';
import 'package:venturo_skeleton/app/global_widgets/images/app_network_image.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';

class ProductCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback? onTap;

  const ProductCard({super.key, required this.product, this.onTap});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSizes.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppNetworkImage(url: product.thumbnail, width: 76, height: 76),
          const Gap(AppSizes.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: context.textTheme.titleSmall,
                ),
                const Gap(AppSizes.xs),
                Text(
                  product.category.titleizeSlug,
                  style: context.textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const Gap(AppSizes.sm),
                Row(
                  children: [
                    Icon(
                      AdaptiveIcons.star,
                      size: AppSizes.iconXs,
                      color: AppColors.warning,
                    ),
                    const Gap(AppSizes.xs),
                    Text(
                      product.rating.toStringAsFixed(1),
                      style: context.textTheme.labelMedium,
                    ),
                    if (!product.inStock) ...[
                      const Gap(AppSizes.sm),
                      Text(
                        'Out of stock',
                        style: context.textTheme.labelSmall?.copyWith(
                          color: AppColors.danger,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const Gap(AppSizes.sm),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (product.hasDiscount)
                Text(
                  Formatters.currency(product.price),
                  style: context.textTheme.labelSmall?.copyWith(
                    color: AppColors.textTertiary,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
              Text(
                Formatters.currency(product.discountedPrice),
                style: context.textTheme.titleSmall?.copyWith(
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
