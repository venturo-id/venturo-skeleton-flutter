import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:webview_flutter/webview_flutter.dart';

class GalleryWebviewController extends BaseController {
  late final WebViewController web;

  final RxDouble progress = 0.0.obs;
  final RxBool loading = true.obs;
  final RxString currentUrl = 'https://flutter.dev'.obs;

  late final TextEditingController urlInput;

  static const _initialUrl = 'https://flutter.dev';

  @override
  void onInit() {
    super.onInit();
    urlInput = TextEditingController(text: _initialUrl);
    web = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (p) => progress.value = p / 100,
          onPageStarted: (_) => loading.value = true,
          onPageFinished: (url) {
            loading.value = false;
            currentUrl.value = url;
            urlInput.text = url;
          },
          onNavigationRequest: (_) => NavigationDecision.navigate,
        ),
      )
      ..loadRequest(Uri.parse(_initialUrl));
  }

  @override
  void onClose() {
    urlInput.dispose();
    super.onClose();
  }

  void go(String url) {
    var target = url.trim();
    if (!target.startsWith('http://') && !target.startsWith('https://')) {
      target = 'https://$target';
    }
    web.loadRequest(Uri.parse(target));
  }

  void back() => web.goBack();

  void forward() => web.goForward();

  void reload() => web.reload();
}
