import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/constants/api_constants.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/shared/models/paginated_list.dart';
import 'package:venturo_skeleton/app/shared/models/product_model.dart';
import 'package:venturo_skeleton/app/shared/repositories/base_repository.dart';

/// Module-local data layer for products. Owns both the HTTP call and the
/// error-to-[ApiResult] mapping — there is no separate provider class. Swap
/// between real and mock backends via `BASE_URL` in the env file rather than
/// a runtime branch.
class ProductRepository extends BaseRepository {
  final Dio _dio;
  ProductRepository(this._dio);

  Future<ApiResult<PaginatedList<ProductModel>>> getProducts({
    int limit = 20,
    int skip = 0,
  }) {
    return guard(() async {
      final res = await _dio.get(
        ApiConstants.products,
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return PaginatedList.fromJson(
        res.data as Map<String, dynamic>,
        itemsKey: 'products',
        fromJson: ProductModel.fromJson,
      );
    });
  }

  Future<ApiResult<PaginatedList<ProductModel>>> search({
    required String query,
    int limit = 20,
    int skip = 0,
  }) {
    return guard(() async {
      final res = await _dio.get(
        ApiConstants.productsSearch,
        queryParameters: {'q': query, 'limit': limit, 'skip': skip},
      );
      return PaginatedList.fromJson(
        res.data as Map<String, dynamic>,
        itemsKey: 'products',
        fromJson: ProductModel.fromJson,
      );
    });
  }

  Future<ApiResult<PaginatedList<ProductModel>>> byCategory({
    required String slug,
    int limit = 20,
    int skip = 0,
  }) {
    return guard(() async {
      final res = await _dio.get(
        ApiConstants.productsByCategory(slug),
        queryParameters: {'limit': limit, 'skip': skip},
      );
      return PaginatedList.fromJson(
        res.data as Map<String, dynamic>,
        itemsKey: 'products',
        fromJson: ProductModel.fromJson,
      );
    });
  }

  Future<ApiResult<List<String>>> categories() {
    return guard(() async {
      final res = await _dio.get(ApiConstants.categoryList);
      return (res.data as List).map((e) => e.toString()).toList();
    });
  }

  Future<ApiResult<ProductModel>> getById(int id) {
    return guard(() async {
      final res = await _dio.get(ApiConstants.productById(id));
      return ProductModel.fromJson(res.data as Map<String, dynamic>);
    });
  }
}
