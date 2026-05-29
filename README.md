# Venturo Skeleton — Flutter GetX (MVC) + Adaptive UI

A production-ready starting point for Flutter apps using **GetX in an MVC layout**, a
thin **adaptive UI layer** that renders **native Material on Android and Cupertino on
iOS**, a catalog of **global components**, and a **dummy API integration**
(dummyjson.com) wired the way GetX MVC is meant to be used.

> New to the codebase? Read `CLAUDE.md` and `docs/PATTERNS.md` first — they define the
> rules every feature must follow.

## Highlights

- **GetX MVC**: `View → Controller → Repository → Provider`, bindings per feature, GetX routing.
- **Adaptive "native look"**: `AdaptiveScaffold`, adaptive nav bar/buttons/switches/dialogs/action sheets/pickers. A runtime toggle (in the Components tab) lets you preview iOS on Android and vice-versa.
- **Global components**: buttons, inputs, **search field (debounced)**, **single/multi select bottom sheet with search**, **date & date-range pickers**, confirm dialog/sheet, snackbars, loading/empty/error states, shimmer skeletons, cards, chips, cached network image.
- **Networking**: `dio` + interceptors (auth token, 401 → logout, logging), a sealed `ApiResult<T>`, typed `ApiException`.
- **Dummy integration**: real calls to dummyjson, plus a `USE_MOCK` flag for offline/local data.
- **State handling**: `BaseController` + `ViewStatus` + `AppStateView` remove loading/error boilerplate.
- **Flavors**: `dev` / `staging` / `prod` with separate entry points, env files, app ids, and app names (`docs/FLAVORS.md`).
- **Firebase**: Analytics (auto screen tracking) + Crashlytics, wired per-flavor and safe-no-op until configured (`docs/FIREBASE.md`).
- **Security**: secrets via `--dart-define-from-file`, tokens in encrypted `flutter_secure_storage`, optional cert pinning, obfuscation & R8/ProGuard guidance (`docs/SECURITY.md`).

## Prerequisites

- Flutter **3.27+** (stable). Check with `flutter --version`.
- This repo currently contains the Dart source (`lib/`), config, and docs. The native
  platform folders (`android/`, `ios/`, `web/`, etc.) are **not** committed.

## First-time setup

```bash
# 1) From the project root, generate the missing platform folders.
#    This does NOT touch lib/ — it only adds android/ios/etc.
#    (--project-name because the folder name has hyphens; --org sets the base appId.)
flutter create --project-name venturo_skeleton --org com.venturo.skeleton .

# 2) Install dependencies.
flutter pub get

# 3) Create your env file from the template (env/*.json is gitignored).
cp env/dev.json.example env/dev.json

# 4) Run a flavor (entry point + native --flavor + env file).
flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
# `flutter run` with no -t defaults to the dev flavor.
# For offline mock data, set "USE_MOCK": true inside env/dev.json.
```

> Flavors need native product-flavor config in `android/`/`ios/` (added after
> `flutter create .`). Follow `docs/FLAVORS.md` for the exact Gradle/Xcode snippets,
> and use the helper scripts in `scripts/` or the VS Code launch configs in `.vscode/`.

### Demo credentials (dummyjson)

The login screen is pre-filled with:

```
username: emilys
password: emilyspass
```

## Flavors & configuration

The active **flavor** is chosen by the entry point (`lib/main_<flavor>.dart`) + the native
`--flavor` flag. Flavor-level flags (app name, Firebase on/off, cert pins) live in
`lib/app/core/config/flavor.dart`. Runtime config (base URL, mock, timeouts) lives in
`lib/app/core/config/app_config.dart` and is overridable per build via an env file passed
with `--dart-define-from-file`:

| Env key      | Default                 | Purpose                                |
|--------------|-------------------------|----------------------------------------|
| `BASE_URL`   | per-flavor default      | Override the API base URL              |
| `USE_MOCK`   | `false`                 | Return local fake data instead of HTTP |
| *(secrets)*  | —                       | Any API keys; read via `String.fromEnvironment` |

Env files (`env/dev.json`, `env/staging.json`, `env/prod.json`) are **gitignored**; only the
`*.example` templates are committed. NEVER hardcode secrets — see `docs/SECURITY.md`.
Full flavor setup (Gradle/Xcode/IDE) is in `docs/FLAVORS.md`.

## Project structure

```
lib/
├── main.dart / main_dev.dart / main_staging.dart / main_prod.dart  # flavor entry points
├── bootstrap.dart                 # shared startup: storage, Firebase, guarded error zone
├── firebase_options.dart          # placeholder until `flutterfire configure` regenerates it
└── app/
    ├── app.dart                        # VenturoApp (GetMaterialApp + analytics observer)
    ├── bindings/initial_binding.dart   # DI for dio, providers, repositories
    ├── routes/                         # app_routes.dart + app_pages.dart
    ├── core/
    │   ├── base/        base_controller.dart  (every controller extends this)
    │   ├── config/      app_config.dart (runtime) + flavor.dart (per-flavor flags)
    │   ├── constants/   api_constants, storage_keys
    │   ├── extensions/  context/string/date helpers
    │   ├── network/     dio_client, interceptors, api_exception, api_result, certificate_pinning
    │   ├── platform/    app_platform.dart      (isCupertino — the adaptive switch)
    │   ├── state/        view_state.dart        (ViewStatus enum)
    │   ├── theme/       colors, sizes, typography, theme
    │   ├── utils/       logger, validators, formatters, debouncer
    │   └── values/      app_strings.dart
    ├── data/
    │   ├── models/      user, product, paginated_list, select_option
    │   ├── providers/   raw Dio calls (auth, product)
    │   ├── repositories/ business data API returning ApiResult (+ mock toggle)
    │   ├── services/    storage (get_storage), secure_storage, analytics, crash_reporting
    │   └── mock/        mock_data.dart
    ├── global_widgets/  # reusable, adaptive UI — reuse before building new
    │   ├── adaptive/    scaffold, app bar, button, text field, switch, loader,
    │   │                dialog, action sheet, refresh, list tile, bottom nav, icons
    │   ├── bottom_sheets/ app_bottom_sheet, selection (1/multi + search), confirm
    │   ├── pickers/     date_picker, date_range_picker
    │   ├── inputs/      app_text_field, search_field
    │   ├── buttons/     app_button
    │   ├── states/      loading / empty / error / app_state_view
    │   ├── feedback/    app_snackbar
    │   ├── layout/      gap, app_card, section_header, app_chip
    │   ├── shimmer/     shimmer
    │   └── images/      app_network_image
    └── modules/         # one folder per feature (MVC)
        ├── splash/  auth/login/  home/  products/  product_detail/
        ├── profile/
        └── components_gallery/   # live demo of every global component
```

Outside `lib/`: `env/*.json.example` (build-time config templates), `scripts/` (run/build
helpers), `.vscode/launch.json` (per-flavor run configs), `.gitignore` (secrets/keystores).

## Where to look

- Adding a feature → `docs/ADD_FEATURE.md`
- The rules → `docs/PATTERNS.md` and `CLAUDE.md`
- Using a component → `docs/COMPONENTS.md` (or open the **Components** tab in-app)
- How the native look works → `docs/ADAPTIVE_UI.md`
- Flavors (dev/staging/prod) → `docs/FLAVORS.md`
- Firebase Analytics + Crashlytics → `docs/FIREBASE.md`
- Security (secrets, secure storage, obfuscation, signing, pinning) → `docs/SECURITY.md`

## Notes

- The **Components** tab is a living style guide — every global widget is demonstrated there.
- The date-range filter on the Products screen filters client-side on a synthesised date
  (the dummy API has no per-product date) purely to demonstrate the picker; swap in a real
  field for production.
"# venturo-skeleton-flutter" 
