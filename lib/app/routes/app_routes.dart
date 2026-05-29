/// All route names live here as constants. Reference `Routes.home`, never a raw
/// `'/home'` string. Keep in sync with [AppPages].
abstract class Routes {
  Routes._();

  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String productDetail = '/product-detail';
}
