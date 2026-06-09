import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/controllers/gallery_controller.dart';
import 'package:venturo_skeleton/app/modules/home/controllers/home_controller.dart';
import 'package:venturo_skeleton/app/modules/products/bindings/products_binding.dart';
import 'package:venturo_skeleton/app/modules/profile/controllers/profile_controller.dart';

/// Binds the Home shell AND its tab controllers, because all tabs live inside a
/// single IndexedStack route. Each tab still has its own binding so it can also
/// be pushed as a standalone route — we compose those bindings here so each
/// tab's module-local dependencies (e.g. repositories) stay defined in one
/// place.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    ProductsBinding().dependencies();
    Get.lazyPut<GalleryController>(() => GalleryController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
