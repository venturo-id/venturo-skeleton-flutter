import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/components_gallery/controllers/gallery_controller.dart';
import 'package:venturo_skeleton/app/modules/home/controllers/home_controller.dart';
import 'package:venturo_skeleton/app/modules/products/controllers/products_controller.dart';
import 'package:venturo_skeleton/app/modules/profile/controllers/profile_controller.dart';

/// Binds the Home shell AND its tab controllers, because all tabs live inside a
/// single IndexedStack route. Each tab still has its own controller/view/binding
/// so it can also be pushed as a standalone route if needed later.
class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<HomeController>(() => HomeController());
    Get.lazyPut<ProductsController>(() => ProductsController());
    Get.lazyPut<GalleryController>(() => GalleryController());
    Get.lazyPut<ProfileController>(() => ProfileController());
  }
}
