import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/modules/gallery_features/webview/controllers/webview_controller.dart';
import 'package:webview_flutter/webview_flutter.dart';

class WebviewView extends GetView<GalleryWebviewController> {
  const WebviewView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Webview',
      useSafeArea: false,
      actions: [
        IconButton(
          icon: const Icon(Icons.refresh),
          onPressed: controller.reload,
          tooltip: 'Reload',
        ),
      ],
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _UrlBar(controller: controller),
            Obx(() {
              if (!controller.loading.value) return const SizedBox.shrink();
              return LinearProgressIndicator(
                value: controller.progress.value == 0
                    ? null
                    : controller.progress.value,
                backgroundColor: AppColors.primaryLight,
                color: AppColors.primary,
                minHeight: 3,
              );
            }),
            Expanded(
              child: WebViewWidget(controller: controller.web),
            ),
            _NavBar(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _UrlBar extends StatelessWidget {
  final GalleryWebviewController controller;

  const _UrlBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller.urlInput,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.go,
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.md,
                  vertical: AppSizes.sm,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                isDense: true,
                hintText: 'https://',
              ),
              onSubmitted: controller.go,
            ),
          ),
          const SizedBox(width: AppSizes.sm),
          TextButton(
            onPressed: () => controller.go(controller.urlInput.text),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.md,
                vertical: AppSizes.sm,
              ),
            ),
            child: const Text('Go'),
          ),
        ],
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  final GalleryWebviewController controller;

  const _NavBar({required this.controller});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: controller.back,
              tooltip: 'Back',
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios_rounded),
              onPressed: controller.forward,
              tooltip: 'Forward',
            ),
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: controller.reload,
              tooltip: 'Reload',
            ),
          ],
        ),
      ),
    );
  }
}
