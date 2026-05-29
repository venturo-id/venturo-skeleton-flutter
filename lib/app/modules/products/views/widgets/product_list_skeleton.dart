import 'package:flutter/material.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/gap.dart';
import 'package:venturo_skeleton/app/global_widgets/shimmer/shimmer.dart';

/// Skeleton placeholder shown while the first page of products loads.
class ProductListSkeleton extends StatelessWidget {
  const ProductListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return ShimmerLoading(
      child: ListView.separated(
        padding: const EdgeInsets.all(AppSizes.lg),
        itemCount: 8,
        separatorBuilder: (_, __) => const Gap(AppSizes.md),
        itemBuilder: (_, __) => const _SkeletonRow(),
      ),
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ShimmerBox(width: 76, height: 76, radius: AppSizes.radiusMd),
        const Gap(AppSizes.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ShimmerBox(width: double.infinity, height: 14),
              Gap(AppSizes.sm),
              ShimmerBox(width: 140, height: 12),
              Gap(AppSizes.sm),
              ShimmerBox(width: 80, height: 12),
            ],
          ),
        ),
      ],
    );
  }
}
