import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/constants/api_constants.dart';
import 'package:venturo_skeleton/app/data/models/paginated_list.dart';
import 'package:venturo_skeleton/app/data/models/product_model.dart';

/// Raw data source for product endpoints.
class ProductProvider {
  final Dio _dio;
  ProductProvider(this._dio);

  Future<PaginatedList<ProductModel>> getProducts({
    int limit = 20,
    int skip = 0,
  }) async {
    final res = await _dio.get(
      ApiConstants.products,
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return PaginatedList.fromJson(
      res.data as Map<String, dynamic>,
      itemsKey: 'products',
      fromJson: ProductModel.fromJson,
    );
  }

  Future<PaginatedList<ProductModel>> search({
    required String query,
    int limit = 20,
    int skip = 0,
  }) async {
    final res = await _dio.get(
      ApiConstants.productsSearch,
      queryParameters: {'q': query, 'limit': limit, 'skip': skip},
    );
    return PaginatedList.fromJson(
      res.data as Map<String, dynamic>,
      itemsKey: 'products',
      fromJson: ProductModel.fromJson,
    );
  }

  Future<PaginatedList<ProductModel>> byCategory({
    required String slug,
    int limit = 20,
    int skip = 0,
  }) async {
    final res = await _dio.get(
      ApiConstants.productsByCategory(slug),
      queryParameters: {'limit': limit, 'skip': skip},
    );
    return PaginatedList.fromJson(
      res.data as Map<String, dynamic>,
      itemsKey: 'products',
      fromJson: ProductModel.fromJson,
    );
  }

  Future<List<String>> categories() async {
    final res = await _dio.get(ApiConstants.categoryList);
    return (res.data as List).map((e) => e.toString()).toList();
  }

  Future<ProductModel> getById(int id) async {
    final res = await _dio.get(ApiConstants.productById(id));
    return ProductModel.fromJson(res.data as Map<String, dynamic>);
  }
}
