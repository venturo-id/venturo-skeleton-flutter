import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/network/api_exception.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/core/state/view_state.dart';
import 'package:venturo_skeleton/app/modules/products/controllers/products_controller.dart';
import 'package:venturo_skeleton/app/modules/products/repositories/product_repository.dart';
import 'package:venturo_skeleton/app/shared/models/paginated_list.dart';
import 'package:venturo_skeleton/app/shared/models/product_model.dart';

typedef ProductPage = ApiResult<PaginatedList<ProductModel>>;

/// Records every call and answers with [page] / [categoryList].
class FakeProductRepository extends Fake implements ProductRepository {
  ProductPage page = _pageOf([1, 2], total: 2);
  ApiResult<List<String>> categoryList = const ApiResult.success(['beauty']);
  final List<String> calls = [];

  @override
  Future<ProductPage> getProducts({int limit = 20, int skip = 0}) async {
    calls.add('getProducts skip=$skip');
    return page;
  }

  @override
  Future<ProductPage> search({
    required String query,
    int limit = 20,
    int skip = 0,
  }) async {
    calls.add('search q=$query skip=$skip');
    return page;
  }

  @override
  Future<ApiResult<List<String>>> categories() async => categoryList;
}

ProductPage _pageOf(List<int> ids, {required int total, int skip = 0}) {
  final items = [for (final id in ids) _product(id)];
  return ApiResult.success(
    PaginatedList(items: items, total: total, skip: skip, limit: 20),
  );
}

ProductModel _product(int id) => ProductModel(
      id: id,
      title: 'Product $id',
      description: '',
      price: 10,
      discountPercentage: 0,
      rating: 4,
      stock: 1,
      category: 'beauty',
      thumbnail: '',
    );

void main() {
  late FakeProductRepository repository;

  setUp(() {
    Get.testMode = true;
    repository = Get.put<ProductRepository>(FakeProductRepository())
        as FakeProductRepository;
  });
  tearDown(Get.reset);

  group('first load', () => _firstLoadTests(() => repository));
  group('search and paging', () => _searchAndPagingTests(() => repository));
}

Future<ProductsController> _start() async {
  final controller = Get.put(ProductsController());
  await pumpEventQueue();
  return controller;
}

void _firstLoadTests(FakeProductRepository Function() repository) {
  test('loads the first page and the categories', () async {
    final controller = await _start();

    expect(controller.status.value, ViewStatus.success);
    expect(controller.products.map((p) => p.id), [1, 2]);
    expect(controller.categories, ['beauty']);
    expect(controller.hasMore.value, isFalse);
  });

  test('shows the empty state for an empty page', () async {
    repository().page = _pageOf([], total: 0);
    final controller = await _start();

    expect(controller.status.value, ViewStatus.empty);
  });

  test('shows the error state with the repository message', () async {
    repository().page = const ApiResult.failure(
      ApiException(message: 'No internet connection.'),
    );
    final controller = await _start();

    expect(controller.status.value, ViewStatus.error);
    expect(controller.errorMessage.value, 'No internet connection.');
  });
}

void _searchAndPagingTests(FakeProductRepository Function() repository) {
  test('searches with the trimmed query from the first page', () async {
    final controller = await _start();
    repository().calls.clear();

    controller.onSearchChanged('  phone ');
    await pumpEventQueue();

    expect(repository().calls, ['search q=phone skip=0']);
  });

  test('loadMore appends the next page from the current offset', () async {
    repository().page = _pageOf([1, 2], total: 3);
    final controller = await _start();
    repository().page = _pageOf([3], total: 3, skip: 2);

    await controller.loadMore();

    expect(repository().calls.last, 'getProducts skip=2');
    expect(controller.products.map((p) => p.id), [1, 2, 3]);
    expect(controller.hasMore.value, isFalse);
  });
}
