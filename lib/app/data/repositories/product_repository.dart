import 'package:venturo_skeleton/app/core/config/app_config.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/data/mock/mock_data.dart';
import 'package:venturo_skeleton/app/data/models/paginated_list.dart';
import 'package:venturo_skeleton/app/data/models/product_model.dart';
import 'package:venturo_skeleton/app/data/providers/product_provider.dart';
import 'package:venturo_skeleton/app/data/repositories/base_repository.dart';

class ProductRepository extends BaseRepository {
  final ProductProvider _provider;
  final AppConfig _config;

  ProductRepository({
    required ProductProvider provider,
    required AppConfig config,
  }) : _provider = provider,
       _config = config;

  Future<ApiResult<PaginatedList<ProductModel>>> getProducts({
    int limit = 20,
    int skip = 0,
  }) {
    return guard(() async {
      if (_config.useMock) return _mockPage(limit: limit, skip: skip);
      return _provider.getProducts(limit: limit, skip: skip);
    });
  }

  Future<ApiResult<PaginatedList<ProductModel>>> search({
    required String query,
    int limit = 20,
    int skip = 0,
  }) {
    return guard(() async {
      if (_config.useMock) {
        final filtered = MockData.products
            .where(
              (p) =>
                  p.title.toLowerCase().contains(query.toLowerCase()) ||
                  p.category.contains(query.toLowerCase()),
            )
            .toList();
        return _mockPage(limit: limit, skip: skip, source: filtered);
      }
      return _provider.search(query: query, limit: limit, skip: skip);
    });
  }

  Future<ApiResult<PaginatedList<ProductModel>>> byCategory({
    required String slug,
    int limit = 20,
    int skip = 0,
  }) {
    return guard(() async {
      if (_config.useMock) {
        final filtered = MockData.products
            .where((p) => p.category == slug)
            .toList();
        return _mockPage(limit: limit, skip: skip, source: filtered);
      }
      return _provider.byCategory(slug: slug, limit: limit, skip: skip);
    });
  }

  Future<ApiResult<List<String>>> categories() {
    return guard(() async {
      if (_config.useMock) {
        await Future<void>.delayed(_config.mockLatency);
        return MockData.categories;
      }
      return _provider.categories();
    });
  }

  Future<ApiResult<ProductModel>> getById(int id) {
    return guard(() async {
      if (_config.useMock) {
        await Future<void>.delayed(_config.mockLatency);
        return MockData.products.firstWhere(
          (p) => p.id == id,
          orElse: () => MockData.products.first,
        );
      }
      return _provider.getById(id);
    });
  }

  Future<PaginatedList<ProductModel>> _mockPage({
    required int limit,
    required int skip,
    List<ProductModel>? source,
  }) async {
    await Future<void>.delayed(_config.mockLatency);
    final all = source ?? MockData.products;
    final slice = all.skip(skip).take(limit).toList();
    return PaginatedList<ProductModel>(
      items: slice,
      total: all.length,
      skip: skip,
      limit: limit,
    );
  }
}
