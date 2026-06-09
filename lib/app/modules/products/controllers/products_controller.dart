import 'package:flutter/material.dart' show DateTimeRange, ScrollController;
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/core/extensions/date_ext.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/shared/models/paginated_list.dart';
import 'package:venturo_skeleton/app/shared/models/product_model.dart';
import 'package:venturo_skeleton/app/modules/products/repositories/product_repository.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class ProductsController extends BaseController {
  final ProductRepository _repository = Get.find();

  static const int _pageSize = 20;

  final RxList<ProductModel> products = <ProductModel>[].obs;
  final RxList<String> categories = <String>[].obs;

  // Active filters.
  final RxString query = ''.obs;
  final Rxn<String> selectedCategory = Rxn<String>();
  final Rxn<DateTimeRange> dateRange = Rxn<DateTimeRange>();

  // Pagination.
  final RxBool isLoadingMore = false.obs;
  final RxBool hasMore = true.obs;
  int _skip = 0;

  final ScrollController scrollController = ScrollController();

  bool get hasActiveFilter =>
      query.value.isNotEmpty ||
      selectedCategory.value != null ||
      dateRange.value != null;

  /// Products after applying the (demo) client-side date filter.
  List<ProductModel> get visibleProducts {
    final range = dateRange.value;
    if (range == null) return products;
    return products
        .where((p) => _pseudoDate(p).isBetween(range.start, range.end))
        .toList();
  }

  @override
  void onInit() {
    super.onInit();
    scrollController.addListener(_onScroll);
    loadProducts();
    _loadCategories();
  }

  @override
  void onClose() {
    scrollController.dispose();
    super.onClose();
  }

  Future<void> loadProducts() async {
    _skip = 0;
    await runGuarded<PaginatedList<ProductModel>>(
      () => _fetch(skip: 0),
      isEmpty: (data) => data.items.isEmpty,
      onSuccess: (data) {
        products.assignAll(data.items);
        _skip = data.items.length;
        hasMore.value = data.hasMore;
      },
    );
  }

  Future<void> refresh() async {
    _skip = 0;
    final result = await _fetch(skip: 0);
    result.fold((data) {
      products.assignAll(data.items);
      _skip = data.items.length;
      hasMore.value = data.hasMore;
      data.items.isEmpty ? setEmpty() : setSuccess();
    }, (error) => AppSnackbar.error(error.message));
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value || isLoading) return;
    isLoadingMore.value = true;
    final result = await _fetch(skip: _skip);
    result.fold((data) {
      products.addAll(data.items);
      _skip += data.items.length;
      hasMore.value = data.hasMore;
    }, (error) => AppSnackbar.error(error.message));
    isLoadingMore.value = false;
  }

  void onSearchChanged(String value) {
    query.value = value;
    loadProducts();
  }

  void applyCategory(String? slug) {
    selectedCategory.value = slug;
    loadProducts();
  }

  void applyDateRange(DateTimeRange? range) => dateRange.value = range;

  void clearFilters() {
    query.value = '';
    selectedCategory.value = null;
    dateRange.value = null;
    loadProducts();
  }

  /// Picks the right endpoint based on the active search/category filter.
  Future<ApiResult<PaginatedList<ProductModel>>> _fetch({required int skip}) {
    final q = query.value.trim();
    if (q.isNotEmpty) {
      return _repository.search(query: q, limit: _pageSize, skip: skip);
    }
    final category = selectedCategory.value;
    if (category != null) {
      return _repository.byCategory(
        slug: category,
        limit: _pageSize,
        skip: skip,
      );
    }
    return _repository.getProducts(limit: _pageSize, skip: skip);
  }

  Future<void> _loadCategories() async {
    final result = await _repository.categories();
    result.fold((data) => categories.assignAll(data), (_) {});
  }

  void _onScroll() {
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      loadMore();
    }
  }

  // Demo only: the API has no per-product date, so we synthesise one to make the
  // date-range filter demonstrable. Replace with a real model field in prod.
  DateTime _pseudoDate(ProductModel product) =>
      DateTime.now().subtract(Duration(days: product.id));
}
