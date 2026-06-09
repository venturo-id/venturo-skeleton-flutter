import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/core/values/app_strings.dart';
import 'package:venturo_skeleton/app/shared/services/connectivity_service.dart';

/// Wraps [child] and slides a warning strip in from the top whenever the device
/// has no active internet connection. The strip hides automatically when
/// connectivity is restored.
///
/// Wrap the root navigator body (or any subtree) with this widget; it is
/// self-contained and reacts to [ConnectivityService] without any extra wiring.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Obx(() {
          final online = Get.find<ConnectivityService>().isOnline.value;
          return AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: online ? const SizedBox.shrink() : _buildStrip(context),
          );
        }),
        Expanded(child: child),
      ],
    );
  }

  Widget _buildStrip(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.warning,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.lg,
        vertical: AppSizes.sm,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.wifi_off_rounded,
            color: AppColors.white,
            size: AppSizes.iconSm,
          ),
          const SizedBox(width: AppSizes.sm),
          Expanded(
            child: Text(
              AppStrings.noInternetConnection,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
