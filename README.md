# Venturo Skeleton — Flutter GetX (MVC) + Adaptive UI

A production-ready starting point for Flutter apps using **GetX in an MVC layout**, a
thin **adaptive UI layer** that renders **native Material on Android and Cupertino on
iOS**, a catalog of **global components**, and a **dummy API integration**
(dummyjson.com) wired the way GetX MVC is meant to be used.

> New to the codebase? Read `CLAUDE.md` and `docs/PATTERNS.md` first — they define the
> rules every feature must follow.

## Highlights

- **GetX MVC**: `View → Controller → Repository → Provider`, bindings per feature, GetX routing.
- **Adaptive "native look"**: `AdaptiveScaffold` + a full adaptive widget pack — app bar (incl. large-title sliver), nav bar, buttons, text & search fields, switch, checkbox, slider, segmented control, dialogs, action sheets, context menu, refresh, list tile, icons. A runtime toggle (in the Components tab) lets you preview iOS on Android and vice-versa.
- **Global components**: buttons, inputs, **search field (debounced)**, **single/multi select bottom sheet with search**, **date & date-range pickers**, confirm dialog/sheet, snackbars, loading/empty/error states, shimmer skeletons, cards, chips, cached network image, **global offline banner**.
- **Native splash**: `flutter_native_splash` configured per Android 12 SplashScreen API + legacy Android + iOS LaunchScreen — no white flash on cold start.
- **Networking**: `dio` + interceptors — `AuthInterceptor` (Bearer), `RetryInterceptor` (idempotent verbs, exponential backoff + jitter on timeouts / 502 / 503 / 504), `UnauthorizedInterceptor` (queued; refreshes the token and replays the original request, only logs out if refresh itself fails), `LoggingInterceptor`. Plus a sealed `ApiResult<T>` and typed `ApiException`.
- **Platform services**: `ConnectivityService` (RxBool online state), `PermissionService` (camera / photos / location / notifications + "open settings" helper), `HapticService` (light / medium / heavy / selection / success / error).
- **Dummy integration**: real calls to dummyjson, plus a `USE_MOCK` flag for offline/local data.
- **State handling**: `BaseController` + `ViewStatus` + `AppStateView` remove loading/error boilerplate.
- **Flavors**: `dev` / `staging` / `prod` with separate entry points, env files, app ids, and app names (`docs/FLAVORS.md`).
- **Firebase**: Analytics (auto screen tracking) + Crashlytics, wired per-flavor and safe-no-op until configured (`docs/FIREBASE.md`).
- **Security**: secrets via `--dart-define-from-file`, tokens in encrypted `flutter_secure_storage`, optional cert pinning, obfuscation & R8/ProGuard guidance (`docs/SECURITY.md`).

## Prerequisites

- Flutter **3.27+** (stable). The repo is pinned to **3.44.1** via FVM (`.fvmrc`) —
  install with `fvm install 3.44.1 && fvm use 3.44.1`. Verify with `fvm flutter --version`.
- Android & iOS native folders are committed with flavors (`dev`/`staging`/`prod`) and
  `com.venturo.skeleton` as the base application id. If you fork this template for another
  product, regenerate with `flutter create --org <your.reverse.domain> .` and re-apply the
  flavor snippets from `docs/FLAVORS.md`.

## First-time setup

```bash
# 1) Pin the Flutter SDK via FVM (one-off per machine).
fvm install 3.44.1 && fvm use 3.44.1

# 2) Install dependencies.
fvm flutter pub get

# 3) (Re)generate native splash assets only if you change `flutter_native_splash:`
#    in pubspec.yaml. The output is already committed.
fvm dart run flutter_native_splash:create

# 4) Create your env file from the template (env/*.json is gitignored).
cp env/dev.json.example env/dev.json

# 5) Run a flavor (entry point + native --flavor + env file).
fvm flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
# `fvm flutter run` with no -t defaults to the dev flavor.
# For offline mock data, set "USE_MOCK": true inside env/dev.json.

# 6) Install the git hook (commit message format of the Kinerja review).
make hooks            # or: git config core.hooksPath .githooks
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

## Checks (same as CI)

`make check BASE=origin/<target-branch>` runs what CI runs on every pull request to
`production`:

| Target | What it does |
|---|---|
| `make get` | `flutter pub get` |
| `make analyze` | `flutter analyze`; errors/warnings fail anywhere, infos only in files the branch changes (writes a placeholder `lib/firebase_options.dart` when the real one is absent) |
| `make format-check` | `dart format --set-exit-if-changed` on the changed Dart files (`make format` formats `lib` and `test`) |
| `make test` | `flutter test` |
| `make thresholds` | Kinerja structural thresholds (function 50 lines, complexity 10, nesting 4, parameters 5, file 800 / widget 300, magic values) on the changed Dart lines, via `thresholds.py` of the `venturo-kinerja` plugin |
| `make check-changelog` | fails when `lib/` or `pubspec.yaml` changed without an entry in [CHANGELOG.md](CHANGELOG.md) |
| `make check-doc-sync` | fails when `ApiConstants`, a provider, a model, or an endpoint call changed without an update in [docs/api/](docs/api/README.md) |
| `make hooks` | `git config core.hooksPath .githooks`: Conventional Commit subject + Space issue code `[ABC-123]` |

`make` uses `fvm flutter` when FVM is installed; override with `FLUTTER=... DART=...`.
The changed files are compared with `BASE`, which defaults to `git config kinerja.base`,
then `origin/HEAD`, then `origin/production`. In a project created from this skeleton, set
it once per clone: `git config kinerja.base origin/<target-branch>`.

`make thresholds` needs the `venturo-kinerja` plugin installed in Claude Code (enabled by
`.claude/settings.json`), or a checkout of
[venturo-id/venturo-claude](https://github.com/venturo-id/venturo-claude):
`KINERJA_PLUGIN_DIR=<checkout>/plugins/venturo-kinerja make thresholds`.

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
    │   ├── network/     dio_client, api_interceptors (auth/unauthorized+refresh/logging),
    │   │                retry_interceptor, api_exception, api_result, certificate_pinning
    │   ├── platform/    app_platform.dart      (isCupertino — the adaptive switch)
    │   ├── state/        view_state.dart        (ViewStatus enum)
    │   ├── theme/       colors, sizes, typography, theme
    │   ├── utils/       logger, validators, formatters, debouncer
    │   └── values/      app_strings.dart
    ├── data/
    │   ├── models/      user, product, paginated_list, select_option
    │   ├── providers/   raw Dio calls (auth, product)
    │   ├── repositories/ business data API returning ApiResult (+ mock toggle)
    │   ├── services/    storage, secure_storage, analytics, crash_reporting,
    │   │                connectivity, permission, haptic
    │   └── mock/        mock_data.dart
    ├── global_widgets/  # reusable, adaptive UI — reuse before building new
    │   ├── adaptive/    scaffold, large_title app bar, button, text field,
    │   │                search field, switch, checkbox, slider, segmented control,
    │   │                dialog, action sheet, context menu, refresh, list tile,
    │   │                bottom nav, loader, icons
    │   ├── banners/     offline_banner (global, wraps every route)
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
- The rules → `docs/PATTERNS.md`, `CLAUDE.md`, and `.claude/rules/`
- Client-side API contract (endpoints, payload fields) → `docs/api/`
- Changes per release → `CHANGELOG.md`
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
- The token-refresh interceptor calls `AuthRepository.refreshSession()` (POST `/auth/refresh`
  in real mode; mock mode just rotates the in-memory tokens). Point it at your real refresh
  endpoint when you swap dummyjson for production. 
