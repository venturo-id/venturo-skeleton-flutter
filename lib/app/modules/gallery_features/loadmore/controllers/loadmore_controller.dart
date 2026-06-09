import 'package:flutter/material.dart' show ScrollController;
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';

class DemoItem {
  final String title;
  final String subtitle;
  DemoItem({required this.title, required this.subtitle});
}

class LoadmoreController extends BaseController {
  final RxList<DemoItem> items = <DemoItem>[].obs;
  final RxInt page = 0.obs;
  final RxBool hasMore = true.obs;
  final RxBool loadingMore = false.obs;

  final int pageSize = 20;
  final int maxPages = 5;

  late final ScrollController scrollController;

  @override
  void onInit() {
    super.onInit();
    scrollController = ScrollController();
    scrollController.addListener(_onScroll);
    refresh();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  @override
  Future<void> refresh() async {
    page.value = 0;
    items.clear();
    hasMore.value = true;
    setLoading();
    await loadMore();
    setSuccess();
  }

  Future<void> loadMore() async {
    if (loadingMore.value || !hasMore.value) return;
    loadingMore.value = true;
    await Future.delayed(const Duration(milliseconds: 700));
    final currentPage = page.value;
    final newItems = List.generate(
      pageSize,
      (i) => DemoItem(
        title: 'Item ${currentPage * pageSize + i + 1}',
        subtitle: 'Lorem ipsum #${currentPage * pageSize + i + 1}',
      ),
    );
    items.addAll(newItems);
    page.value = currentPage + 1;
    if (page.value >= maxPages) {
      hasMore.value = false;
    }
    loadingMore.value = false;
  }

  void _onScroll() {
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      loadMore();
    }
  }
}
