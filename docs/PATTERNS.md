# Patterns & Rules (authoritative)

These are the conventions every change must follow. If a rule and the existing code ever
disagree, fix the code to match the rule (or update this doc deliberately).

---

## 1. Folder & file layout

```
lib/app/modules/<feature>/
├── controllers/<feature>_controller.dart
├── bindings/<feature>_binding.dart
├── views/<feature>_view.dart
└── views/widgets/<small_widget>.dart   # view-private widgets
```

- File names: `snake_case.dart`. Classes: `PascalCase`. One **public** class per UI file.
- A widget used by exactly one screen lives in that screen's `views/widgets/`.
  A widget reused by 2+ screens graduates to `lib/app/global_widgets/...`.
- Shared, non-UI code goes in `core/` (framework-agnostic helpers) or `data/` (models, IO).

## 2. Naming

| Thing            | Convention                  | Example                       |
|------------------|-----------------------------|-------------------------------|
| Controller       | `<Feature>Controller`       | `ProductsController`          |
| View             | `<Feature>View`             | `ProductsView`               |
| Binding          | `<Feature>Binding`          | `ProductsBinding`            |
| Repository       | `<Domain>Repository`        | `ProductRepository`         |
| Provider         | `<Domain>Provider`          | `ProductProvider`           |
| Model            | `<Name>Model`               | `ProductModel`              |
| Route constant   | `Routes.<feature>`          | `Routes.productDetail`       |
| Rx field         | plain noun (no `rx`/`obs_`) | `final products = <…>[].obs` |

## 3. Models (`data/models/`)

- Immutable (`final` fields, `const` constructor where possible).
- Provide `fromJson` (defensive: null-safe casts with sane defaults) and `toJson` if it is cached/serialised.
- Allowed logic: computed getters only (`fullName`, `discountedPrice`). No networking, no widgets.

```dart
factory ProductModel.fromJson(Map<String, dynamic> json) => ProductModel(
  id: (json['id'] as num?)?.toInt() ?? 0,
  title: json['title'] as String? ?? '',
  // ...
);
```

## 4. Providers (`data/providers/`)

- Hold a `Dio` instance. One method per endpoint. Parse JSON → model.
- **Throw, never catch.** Errors are mapped by the repository.
- No business logic, no storage, no mock branching.

## 5. Repositories (`data/repositories/`)

- Extend `BaseRepository`; return `ApiResult<T>`; **never throw**.
- Wrap calls in `guard(() async { ... })` so any error becomes `ApiFailure(ApiException)`.
- Own the **mock toggle**: `if (_config.useMock) { return <fake> }` inside `guard`.
- Own session persistence (e.g. save tokens after login).

```dart
Future<ApiResult<UserModel>> login({required String username, required String password}) {
  return guard(() async {
    if (_config.useMock) { /* return mock */ }
    final data = await _provider.login(username: username, password: password);
    final user = UserModel.fromJson(data);
    await _storage.saveSession(accessToken: data['accessToken'] as String, user: user);
    return user;
  });
}
```

## 6. Controllers (`modules/.../controllers/`)

- **Always** `extends BaseController`.
- Hold state as `Rx` / `Rxn` / `RxList`. Expose intent methods (`loadX`, `submit`, `applyFilter`).
- Use the helpers — do not hand-roll loading/try-catch:
  - `runGuarded(...)` for the screen's primary data load (drives `ViewStatus`).
  - `runAction(...)` for submit/delete/toggle side-effects (drives `isBusy`, guards double-taps).
- **Forbidden in controllers**: `BuildContext`, widgets, `Dio`/providers, `dummyjson` URLs,
  `Platform.isIOS`, `MediaQuery`. Navigation (`Get.toNamed`) and `AppSnackbar` are allowed.
- Dispose `TextEditingController` / `ScrollController` in `onClose`.

```dart
class ProductsController extends BaseController {
  final ProductRepository _repo = Get.find();
  final RxList<ProductModel> products = <ProductModel>[].obs;

  @override
  void onInit() { super.onInit(); loadProducts(); }

  Future<void> loadProducts() => runGuarded(
    () => _repo.getProducts(),
    isEmpty: (data) => data.items.isEmpty,
    onSuccess: (data) => products.assignAll(data.items),
  );
}
```

## 7. Views (`modules/.../views/`)

- `class XView extends GetView<XController>` with a `const` constructor.
- Use `AdaptiveScaffold` (never raw `Scaffold` for a screen).
- Compose from `global_widgets` first. Read state inside `Obx`. Keep `build` declarative.
- Open dialogs/sheets/pickers HERE and pass the result to a controller method:

```dart
Future<void> _pickCategory() async {
  final result = await SelectionBottomSheet.single<String>(title: 'Category', options: ...);
  if (result != null) controller.applyCategory(result);
}
```

- The **boundary rule**: input-gathering UI (sheets/dialogs/pickers) is triggered from the
  view; pure feedback (`AppSnackbar.success/error`) may be fired from the controller.

## 8. State handling

- Page status is a `ViewStatus` (`idle/loading/success/empty/error`) owned by `BaseController`.
- Render it with `AppStateView` wrapped in `Obx`:

```dart
Obx(() => AppStateView(
  status: controller.status.value,
  errorMessage: controller.errorMessage.value,
  onRetry: controller.loadProducts,
  loadingWidget: const ProductListSkeleton(),
  builder: () => _buildContent(),
));
```

- Wrap the **smallest** subtree in `Obx`. Every `Obx` must read at least one `.value`.
- Prefer `RxList.assignAll` / `addAll` over reassigning the list.

## 9. Error handling

- Providers throw → repositories convert to `ApiException` via `BaseRepository.guard`.
- Controllers handle failures through `runGuarded`/`runAction` callbacks (`onError`) or by
  switching on the `ApiResult` with `.fold(...)`.
- Show user-facing errors with `AppSnackbar.error(e.message)` or the `ErrorView` (via `AppStateView`).
- Never surface a raw `DioException` or stack trace to the UI.

## 10. Dependency injection

- **Services** (storage, dio): `Get.put(..., permanent: true)` in `main()` / `InitialBinding`.
- **Providers & repositories**: `Get.lazyPut(..., fenix: true)` in `InitialBinding`.
- **Controllers**: `Get.lazyPut(() => XController())` in the feature `Binding`, attached to the route in `AppPages`.
- Access dependencies with `Get.find<T>()`. Never construct a repository/provider inside a controller.

## 11. Routing

- Add a `Routes.<name>` constant in `app_routes.dart`.
- Register a `GetPage(name:, page:, binding:)` in `app_pages.dart`.
- Navigate with `Get.toNamed(Routes.x, arguments: ...)`; read args via `Get.arguments`.

## 12. Theming & constants (no magic values)

| Need            | Use                          |
|-----------------|------------------------------|
| Color           | `AppColors.*`                |
| Spacing/radius  | `AppSizes.*`                 |
| Text style      | `context.textTheme.*`        |
| Copy / strings  | `AppStrings.*`               |
| Endpoint path   | `ApiConstants.*`             |
| Storage key     | `StorageKeys.*`              |
| Base URL / flag | `AppConfig.instance.*`       |

## 13. Adaptive / native look

- Choose Material vs Cupertino with `AppPlatform.isCupertino` **only**.
- Build screens with `AdaptiveScaffold`; use the adaptive widgets in `global_widgets/adaptive/`.
- Never import `dart:io` `Platform` in UI code. See `docs/ADAPTIVE_UI.md`.

## 14. Lints / style

- `flutter analyze` must be clean. Single quotes, trailing commas, `const` constructors, package imports (`package:venturo_skeleton/...`).
- Return types are explicit. Comments explain WHY, sparingly.

---

## Pull-request checklist

- [ ] New feature lives under `modules/<feature>/` with controller + view + binding (+ widgets).
- [ ] Controller extends `BaseController`; uses `runGuarded`/`runAction`; no `BuildContext`/`Dio`.
- [ ] Data goes View → Controller → Repository → Provider. Repository returns `ApiResult`.
- [ ] Mock path implemented (`USE_MOCK=true` still works).
- [ ] Screen uses `AdaptiveScaffold`; UI reuses `global_widgets`; platform via `AppPlatform`.
- [ ] No magic colors/sizes/strings/URLs. Route + binding registered in `AppPages`.
- [ ] Controllers dispose controllers/timers in `onClose`. `Obx` wraps the smallest subtree.
- [ ] `flutter analyze` passes.
