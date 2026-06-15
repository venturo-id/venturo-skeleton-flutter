# CLAUDE.md — Rules for working in this repo

This is a **Flutter + GetX (MVC)** skeleton with an **adaptive (native Android/iOS) UI** layer
and a dummy API integration. When adding a feature or fixing a bug, you MUST stay
inside the patterns below. Full details live in `docs/` — read them before large changes:

- `docs/ARCHITECTURE.md` — the layers and how data flows.
- `docs/PATTERNS.md` — the authoritative rulebook (naming, structure, state, errors).
- `docs/ADD_FEATURE.md` — copy-paste playbook for a NEW module.
- `docs/COMPONENTS.md` — the global widget catalog (reuse before building new UI).
- `docs/ADAPTIVE_UI.md` — how the native look works and how to extend it.
- `docs/FLAVORS.md` — dev/staging/prod flavors, entry points, native config.
- `docs/FIREBASE.md` — Analytics + Crashlytics setup (per flavor).
- `docs/SHOREBIRD.md` — Shorebird code push (OTA) per flavor.
- `docs/SECURITY.md` — secrets, secure storage, obfuscation, signing, pinning.

## The layers (never skip a layer)

```
View (GetView)  →  Controller (GetxController)  →  Repository  →  Provider (Dio)  →  API
   widgets only       state + logic              ApiResult       raw call + parse
```

- **View**: dumb. Reads controller state via `Obx`, calls controller methods. No business logic, no `Dio`, no `http`.
- **Controller**: extends `BaseController`. Holds `Rx` state, calls repositories, drives `ViewStatus`. No `BuildContext`, no widgets.
- **Repository**: extends `BaseRepository`, returns `ApiResult<T>`, handles the `useMock` toggle. The ONLY thing controllers talk to for data.
- **Provider**: raw `Dio` calls + JSON parsing. Throws; never catches.
- **Model**: immutable, `fromJson`/`toJson`, no logic beyond computed getters.

## Hard rules (do not violate)

1. **One feature = one folder** under `lib/app/modules/<feature>/` with `controllers/`, `views/`, `bindings/`, and `views/widgets/`. Always create the matching **binding** and register it in `lib/app/routes/app_pages.dart`.
2. **Every controller extends `BaseController`** and uses `runGuarded` (page loads) or `runAction` (submit/side-effects). Don't hand-roll loading/try-catch.
3. **Data access only through a repository.** Controllers never import `Dio`, a provider, or `dummyjson` URLs.
4. **Repositories return `ApiResult<T>`** and never throw. Map errors via `BaseRepository.guard`.
5. **Screens use `AdaptiveScaffold`**, not `Scaffold`. Build UI from `lib/app/global_widgets/` first; only add a new global widget if it's truly reusable.
6. **Native look comes from the adaptive layer.** Decide Material vs Cupertino via `AppPlatform.isCupertino` only. Never call `Platform.isIOS` / `dart:io` in UI.
7. **No magic values.** Colors → `AppColors`, spacing/radius → `AppSizes`, text styles → `context.textTheme`, copy → `AppStrings`, endpoints → `ApiConstants`, storage keys → `StorageKeys`, base URL/flags → `AppConfig`.
8. **Presentation vs state**: dialogs/sheets/pickers that gather input are opened from the **View**, and the result is passed to a controller method. Snackbars/toasts (`AppSnackbar`) may be called from controllers (they're context-free feedback).
9. **Dependency injection**: services (storage, dio) are permanent in `InitialBinding`; providers/repositories are `lazyPut(..., fenix: true)` there; controllers are `lazyPut` in their feature binding.
10. **Reactivity**: expose state as `Rx`/`Rxn`/`RxList`; wrap only the smallest reactive subtree in `Obx`. Dispose `TextEditingController`/`ScrollController` in `onClose`.
11. **Secrets & flavors**: NEVER hardcode API keys/secrets in Dart. Pass them via env files (`env/<flavor>.json` + `--dart-define-from-file`) and read through `AppConfig` / `String.fromEnvironment`. Store auth tokens/secrets ONLY in `SecureStorageService` (Keychain/Keystore) — never `get_storage`/SharedPreferences. Per-flavor flags (app name, Firebase on/off, cert pins) live in `FlavorConfig`; runtime config (baseUrl, useMock) in `AppConfig`. App-wide services (storage, secure storage, analytics, crash reporting) are registered in `lib/bootstrap.dart` before `runApp`; everything else in `InitialBinding`/feature bindings.
12. **Observability**: screen views are tracked automatically (analytics route observer). Log domain events via `AnalyticsService`; report caught/non-fatal errors via `CrashReportingService` (both no-op safely when the flavor disables Firebase). Don't call FirebaseAnalytics/Crashlytics directly.

## Style

- `flutter analyze` must pass clean (lints in `analysis_options.yaml`). Use package imports, single quotes, trailing commas, `const` where possible.
- File names are `snake_case.dart`; classes are `PascalCase`. One public class per UI file.
- Comments explain WHY, not WHAT. Don't add narration comments.

## Useful commands

```bash
flutter create .            # first time only: generate android/ios/etc.
flutter pub get
cp env/dev.json.example env/dev.json   # create your env file (gitignored)

# Run a flavor (entry point + native flavor + env file):
flutter run --flavor dev     -t lib/main_dev.dart     --dart-define-from-file=env/dev.json
flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json
flutter run --flavor prod    -t lib/main_prod.dart    --dart-define-from-file=env/prod.json

# Offline mock data: set "USE_MOCK": true in the env file.
# Release build (prod) with obfuscation:
flutter build appbundle --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json --obfuscate --split-debug-info=build/symbols/prod

flutter analyze
```

`flutter run` (no `-t`) defaults to the dev flavor. Demo login (dummyjson): username `emilys` / password `emilyspass` (pre-filled on the login screen).
