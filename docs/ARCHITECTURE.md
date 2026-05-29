# Architecture

A pragmatic **GetX MVC** with a clean data layer and an adaptive UI layer.

## Layered overview

```
┌─────────────────────────────────────────────────────────────────┐
│ VIEW            GetView<Controller> + global_widgets (adaptive)   │
│                 • renders state via Obx                           │
│                 • calls controller methods                        │
│                 • opens dialogs/sheets/pickers, passes result back │
└───────────────▲──────────────────────────────────┬──────────────┘
                │ reads Rx state                     │ method calls
┌───────────────┴──────────────────────────────────▼──────────────┐
│ CONTROLLER      extends BaseController (GetxController)           │
│                 • Rx state + ViewStatus                           │
│                 • runGuarded / runAction                          │
│                 • NO BuildContext, NO widgets, NO Dio             │
└───────────────▲──────────────────────────────────┬──────────────┘
                │ ApiResult<T>                       │ method calls
┌───────────────┴──────────────────────────────────▼──────────────┐
│ REPOSITORY      extends BaseRepository                            │
│                 • returns ApiResult<T> (never throws)            │
│                 • applies the USE_MOCK toggle                     │
│                 • persists session via StorageService            │
└───────────────▲──────────────────────────────────┬──────────────┘
                │ models (throws DioException)       │ method calls
┌───────────────┴──────────────────────────────────▼──────────────┐
│ PROVIDER        raw Dio calls + JSON → Model                      │
│                 • one method per endpoint                         │
│                 • does NOT catch errors                           │
└──────────────────────────────────────────────────┬──────────────┘
                                                     │ HTTP (dio)
                                                     ▼
                                              dummyjson.com / API
```

## Why each layer exists

- **Provider** isolates the transport (Dio) and the API's JSON shape. If the API changes
  its payload, only the provider + model change.
- **Repository** is the seam for business rules, caching, and the mock toggle. It converts
  every failure into a typed `ApiException` wrapped in `ApiResult`, so nothing above it
  needs `try/catch`. Controllers depend on repositories, which makes them trivial to test
  with a fake repository.
- **Controller** owns screen state and orchestration only. Because it never imports Flutter
  widgets or `BuildContext`, it stays testable and reusable.
- **View** is declarative and swappable. The adaptive layer means the same view renders the
  right native look on each platform.

## Request lifecycle (example: load products)

1. `ProductsView` builds → GetX finds `ProductsController` (registered by `HomeBinding`).
2. `ProductsController.onInit` calls `loadProducts()`.
3. `loadProducts()` → `runGuarded(() => repo.getProducts())` sets `ViewStatus.loading`.
4. `ProductRepository.getProducts()` → `guard(() => provider.getProducts())` (or mock).
5. `ProductProvider.getProducts()` does the Dio GET and parses `PaginatedList<ProductModel>`.
6. Result bubbles up as `ApiResult`. `runGuarded` sets `success`/`empty`/`error` and fills `products`.
7. `Obx(AppStateView(...))` rebuilds and shows the list / skeleton / error.

## Dependency injection (GetX)

- `main()` initialises `GetStorage`, `AppConfig`, and registers `StorageService` (needed before first frame for theme/platform).
- `InitialBinding` (set as `GetMaterialApp.initialBinding`) registers the `DioClient` (permanent) and all providers/repositories (`lazyPut(fenix: true)`).
- Each feature's `Binding` registers its controller(s) with `lazyPut`. Attached to the route in `AppPages`, so controllers are created on navigation and disposed on pop.

## Cross-cutting concerns

- **Auth token** is injected by `AuthInterceptor` (reads `StorageService.accessToken`).
- **401 handling**: `UnauthorizedInterceptor` clears the session and redirects to login.
- **Theme & platform override** persist in `StorageService` and are restored on launch.

See `docs/PATTERNS.md` for the concrete rules and `docs/ADD_FEATURE.md` to add a feature.
