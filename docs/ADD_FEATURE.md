# Playbook: add a new feature

Follow these steps in order. Templates use an example feature **`orders`** with a model
`OrderModel`. Replace names accordingly. This keeps every feature identical in shape — see
`docs/PATTERNS.md` for the why.

## 0. Decide what you need

- A new **screen** only? → steps 4–7 (controller, binding, view, route).
- New screen **+ data**? → all steps.

## 1. Model — `lib/app/shared/models/order_model.dart`

```dart
class OrderModel {
  final int id;
  final String code;
  final double total;

  const OrderModel({required this.id, required this.code, required this.total});

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
        id: (json['id'] as num?)?.toInt() ?? 0,
        code: json['code'] as String? ?? '',
        total: (json['total'] as num?)?.toDouble() ?? 0,
      );

  Map<String, dynamic> toJson() => {'id': id, 'code': code, 'total': total};
}
```

## 2. Endpoint(s) — `lib/app/core/constants/api_constants.dart`

```dart
static const String orders = '/orders';
static String orderById(int id) => '/orders/$id';
```

## 3. Provider — `lib/app/shared/providers/order_provider.dart`

```dart
import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/constants/api_constants.dart';
import 'package:venturo_skeleton/app/shared/models/order_model.dart';
import 'package:venturo_skeleton/app/shared/models/paginated_list.dart';

class OrderProvider {
  final Dio _dio;
  OrderProvider(this._dio);

  Future<PaginatedList<OrderModel>> getOrders({int limit = 20, int skip = 0}) async {
    final res = await _dio.get(ApiConstants.orders,
        queryParameters: {'limit': limit, 'skip': skip});
    return PaginatedList.fromJson(
      res.data as Map<String, dynamic>,
      itemsKey: 'orders',
      fromJson: OrderModel.fromJson,
    );
  }
}
```

## 4. Repository — `lib/app/shared/repositories/order_repository.dart`

```dart
import 'package:venturo_skeleton/app/core/config/app_config.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/shared/models/order_model.dart';
import 'package:venturo_skeleton/app/shared/models/paginated_list.dart';
import 'package:venturo_skeleton/app/shared/providers/order_provider.dart';
import 'package:venturo_skeleton/app/shared/repositories/base_repository.dart';

class OrderRepository extends BaseRepository {
  final OrderProvider _provider;
  final AppConfig _config;
  OrderRepository({required OrderProvider provider, required AppConfig config})
      : _provider = provider,
        _config = config;

  Future<ApiResult<PaginatedList<OrderModel>>> getOrders({int limit = 20, int skip = 0}) {
    return guard(() async {
      if (_config.useMock) {
        await Future<void>.delayed(_config.mockLatency);
        return const PaginatedList<OrderModel>(items: [], total: 0, skip: 0, limit: 0);
      }
      return _provider.getOrders(limit: limit, skip: skip);
    });
  }
}
```

Register the provider + repository in `lib/app/bindings/initial_binding.dart`:

```dart
Get.lazyPut<OrderProvider>(() => OrderProvider(dio), fenix: true);
Get.lazyPut<OrderRepository>(
  () => OrderRepository(provider: Get.find<OrderProvider>(), config: config),
  fenix: true,
);
```

## 5. Controller — `lib/app/modules/orders/controllers/orders_controller.dart`

```dart
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/shared/models/order_model.dart';
import 'package:venturo_skeleton/app/shared/repositories/order_repository.dart';

class OrdersController extends BaseController {
  final OrderRepository _repository = Get.find();
  final RxList<OrderModel> orders = <OrderModel>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadOrders();
  }

  Future<void> loadOrders() => runGuarded(
        () => _repository.getOrders(),
        isEmpty: (data) => data.items.isEmpty,
        onSuccess: (data) => orders.assignAll(data.items),
      );
}
```

## 6. Binding — `lib/app/modules/orders/bindings/orders_binding.dart`

```dart
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/modules/orders/controllers/orders_controller.dart';

class OrdersBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OrdersController>(() => OrdersController());
  }
}
```

## 7. View — `lib/app/modules/orders/views/orders_view.dart`

```dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/theme/app_sizes.dart';
import 'package:venturo_skeleton/app/global_widgets/adaptive/adaptive_scaffold.dart';
import 'package:venturo_skeleton/app/global_widgets/layout/app_card.dart';
import 'package:venturo_skeleton/app/global_widgets/states/app_state_view.dart';
import 'package:venturo_skeleton/app/modules/orders/controllers/orders_controller.dart';

class OrdersView extends GetView<OrdersController> {
  const OrdersView({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      title: 'Orders',
      body: Obx(() => AppStateView(
            status: controller.status.value,
            errorMessage: controller.errorMessage.value,
            onRetry: controller.loadOrders,
            builder: () => ListView.builder(
              padding: const EdgeInsets.all(AppSizes.lg),
              itemCount: controller.orders.length,
              itemBuilder: (_, i) {
                final order = controller.orders[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.md),
                  child: AppCard(child: Text(order.code)),
                );
              },
            ),
          )),
    );
  }
}
```

## 8. Route — `lib/app/routes/`

`app_routes.dart`:

```dart
static const String orders = '/orders';
```

`app_pages.dart`:

```dart
GetPage(
  name: Routes.orders,
  page: () => const OrdersView(),
  binding: OrdersBinding(),
),
```

Navigate: `Get.toNamed(Routes.orders);`

## 9. Verify

```bash
flutter analyze
flutter run --dart-define=USE_MOCK=true   # confirm the mock path works
flutter run                               # confirm the real path works
```

Run through the PR checklist in `docs/PATTERNS.md` before you call it done.
