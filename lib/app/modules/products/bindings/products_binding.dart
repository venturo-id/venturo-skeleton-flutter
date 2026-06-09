import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/network/dio_client.dart';
import 'package:venturo_skeleton/app/modules/products/controllers/products_controller.dart';
import 'package:venturo_skeleton/app/modules/products/repositories/product_repository.dart';

/// Module-local DI. The repository lives next to the controller that uses it
/// (the only consumer), so it's bound here rather than in [InitialBinding].
class ProductsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<ProductRepository>(
      () => ProductRepository(Get.find<DioClient>().dio),
      fenix: true,
    );
    Get.lazyPut<ProductsController>(() => ProductsController());
  }
}
