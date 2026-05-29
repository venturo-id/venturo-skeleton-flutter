/// API endpoint paths (relative to [AppConfig.baseUrl]). Keep every path here
/// so renaming an endpoint touches exactly one place.
class ApiConstants {
  ApiConstants._();

  // ---- Auth (dummyjson) ----
  static const String login = '/auth/login';
  static const String me = '/auth/me';
  static const String refresh = '/auth/refresh';

  // ---- Products (dummyjson) ----
  static const String products = '/products';
  static const String productsSearch = '/products/search';
  static const String categoryList = '/products/category-list';
  static String productById(int id) => '/products/$id';
  static String productsByCategory(String slug) => '/products/category/$slug';
}
