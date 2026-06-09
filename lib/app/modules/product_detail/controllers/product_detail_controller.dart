import 'package:get/get.dart';
import 'package:venturo_skeleton/app/shared/models/product_model.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class ProductDetailController extends GetxController {
  /// The product is passed via `Get.toNamed(..., arguments: product)`.
  late final ProductModel product = Get.arguments as ProductModel;

  void addToCart() {
    AppSnackbar.success('${product.title} added to cart');
  }
}
