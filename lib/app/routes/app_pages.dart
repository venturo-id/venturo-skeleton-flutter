import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/auth/login/bindings/login_binding.dart';
import 'package:venturo_skeleton/app/modules/auth/login/views/login_view.dart';
import 'package:venturo_skeleton/app/modules/home/bindings/home_binding.dart';
import 'package:venturo_skeleton/app/modules/home/views/home_view.dart';
import 'package:venturo_skeleton/app/modules/product_detail/bindings/product_detail_binding.dart';
import 'package:venturo_skeleton/app/modules/product_detail/views/product_detail_view.dart';
import 'package:venturo_skeleton/app/modules/splash/bindings/splash_binding.dart';
import 'package:venturo_skeleton/app/modules/splash/views/splash_view.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

/// The route table. Every screen is a [GetPage] with its binding attached, so
/// dependencies are created lazily when the route is opened and disposed when
/// it's popped. Add new features here (see docs/ADD_FEATURE.md).
class AppPages {
  AppPages._();

  static const String initial = Routes.splash;

  static final List<GetPage<dynamic>> routes = [
    GetPage(
      name: Routes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),
    GetPage(
      name: Routes.login,
      page: () => const LoginView(),
      binding: LoginBinding(),
    ),
    GetPage(
      name: Routes.home,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: Routes.productDetail,
      page: () => const ProductDetailView(),
      binding: ProductDetailBinding(),
    ),
  ];
}
