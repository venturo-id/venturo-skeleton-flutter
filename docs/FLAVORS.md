# Build flavors (dev / staging / prod)

This project ships three build **flavors** so the same codebase can target three
environments without code changes. A flavor selects a different app id, app name, API
base URL, Firebase project, and feature toggles — chosen at **build time**, never at
runtime.

| Aspect                | `dev`                       | `staging`                    | `prod`                  |
|-----------------------|-----------------------------|------------------------------|-------------------------|
| Android `applicationId` | `com.venturo.skeleton.dev`  | `com.venturo.skeleton.stg`   | `com.venturo.skeleton`  |
| iOS bundle id         | `com.venturo.skeleton.dev`  | `com.venturo.skeleton.stg`   | `com.venturo.skeleton`  |
| App display name      | `Venturo Dev`               | `Venturo Staging`            | `Venturo`               |
| API base URL          | dev backend                 | staging backend              | production backend      |
| Mock data (`USE_MOCK`)| usually `true`/optional      | `false`                      | `false`                 |
| Firebase project      | `venturo-dev`               | `venturo-staging`            | `venturo-prod`          |
| Analytics / crash reporting | off                   | on                           | on                      |

Because each flavor has a **distinct application id** (via suffix), `dev`, `staging`, and
`prod` can all be installed side-by-side on the same device.

> **Prerequisites.** The repo intentionally does **not** commit the native folders
> (`android/`, `ios/`, …). Generate them once before applying any native snippet below:
>
> ```bash
> flutter create --project-name venturo_skeleton --org com.venturo.skeleton .
> flutter pub get
> ```
>
> `--org com.venturo.skeleton` makes the generated base application id
> `com.venturo.skeleton` so the suffixes below line up. After this, apply the Gradle /
> Xcode edits in this doc by hand.

---

## 1. The Dart side

Each flavor has its own entry point under `lib/`. They are intentionally tiny — every one
just forwards to a single shared `bootstrap(...)` with a different `Flavor` value, so all
real startup logic stays in one place:

```
lib/main_dev.dart       → bootstrap(Flavor.dev)
lib/main_staging.dart   → bootstrap(Flavor.staging)
lib/main_prod.dart      → bootstrap(Flavor.prod)
```

```dart
// lib/main_dev.dart
import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/bootstrap.dart';

Future<void> main() => bootstrap(Flavor.dev);
```

The `Flavor` enum and the resolved values live in
`lib/app/core/config/flavor.dart` (a `FlavorConfig`). Two inputs feed it:

1. **The entry point** — picks the `Flavor` (`dev`/`staging`/`prod`). This is what the
   `-t lib/main_<flavor>.dart` flag and the IDE configs select.
2. **`--dart-define-from-file`** — injects the per-environment values (base URL, mock
   flag, analytics toggle, etc.) from a JSON file:

   ```
   env/dev.json
   env/staging.json
   env/prod.json
   ```

   These are committed **only** as `env/dev.json.example` (etc.); the real files are
   gitignored because they may hold secrets. Copy them before your first run:

   ```bash
   cp env/dev.json.example     env/dev.json
   cp env/staging.json.example env/staging.json
   cp env/prod.json.example    env/prod.json
   ```

   See `docs/SECURITY.md` for what belongs in these files and what must stay out of git.

> **Both pieces are required.** `-t lib/main_<flavor>.dart` selects the Dart `Flavor`;
> `--flavor <flavor>` selects the **native** (Gradle/Xcode) flavor; and
> `--dart-define-from-file=env/<flavor>.json` supplies the build-time values. Always pass
> all three together so the Dart, native, and config layers agree.

---

## 2. Android product flavors

Add a `flavorDimensions` and three `productFlavors` to the app-level Gradle file. Two
forms are given — use whichever your generated project produced. Newer Flutter projects
use the **Kotlin DSL** (`build.gradle.kts`); older ones use **Groovy** (`build.gradle`).

### 2a. Groovy — `android/app/build.gradle`

```groovy
android {
    namespace "com.venturo.skeleton"

    defaultConfig {
        applicationId "com.venturo.skeleton"
        // ...minSdk / targetSdk / versionCode / versionName left as generated...
    }

    flavorDimensions "env"

    productFlavors {
        dev {
            dimension "env"
            applicationIdSuffix ".dev"
            resValue "string", "app_name", "Venturo Dev"
            manifestPlaceholders = [appName: "Venturo Dev"]
        }
        staging {
            dimension "env"
            applicationIdSuffix ".stg"
            resValue "string", "app_name", "Venturo Staging"
            manifestPlaceholders = [appName: "Venturo Staging"]
        }
        prod {
            dimension "env"
            // no suffix → applicationId stays com.venturo.skeleton
            resValue "string", "app_name", "Venturo"
            manifestPlaceholders = [appName: "Venturo"]
        }
    }
}
```

### 2b. Kotlin DSL — `android/app/build.gradle.kts`

```kotlin
android {
    namespace = "com.venturo.skeleton"

    defaultConfig {
        applicationId = "com.venturo.skeleton"
        // ...minSdk / targetSdk / versionCode / versionName left as generated...
    }

    flavorDimensions += "env"

    productFlavors {
        create("dev") {
            dimension = "env"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Venturo Dev")
            manifestPlaceholders["appName"] = "Venturo Dev"
        }
        create("staging") {
            dimension = "env"
            applicationIdSuffix = ".stg"
            resValue("string", "app_name", "Venturo Staging")
            manifestPlaceholders["appName"] = "Venturo Staging"
        }
        create("prod") {
            dimension = "env"
            // no suffix → applicationId stays com.venturo.skeleton
            resValue("string", "app_name", "Venturo")
            manifestPlaceholders["appName"] = "Venturo"
        }
    }
}
```

### 2c. Wire the app label — `android/app/src/main/AndroidManifest.xml`

The snippets above expose the name two ways; pick **one** and use it consistently.

**Option A — manifest placeholder** (simplest):

```xml
<application
    android:label="${appName}"
    ... >
```

**Option B — string resource** (preferred if you also localise the name). Reference the
`resValue`-generated string and delete the `appName` placeholder lines from Gradle:

```xml
<application
    android:label="@string/app_name"
    ... >
```

### 2d. Run / build a specific Android flavor

`--flavor` must match a `productFlavors` name. Pair it with the Dart entry point:

```bash
flutter run   --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
flutter build apk --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json
```

Per-flavor Firebase config (`google-services.json`) goes in
`android/app/src/<flavor>/google-services.json` — see `docs/FIREBASE.md`.

---

## 3. iOS flavors (Xcode schemes + xcconfig)

iOS has no Gradle equivalent, so flavors are modelled as **build configurations +
schemes**. Do this once in Xcode after `flutter create .`.

1. **Open the workspace:** `open ios/Runner.xcworkspace`.

2. **Create build configurations.** Project navigator → **Runner** project → **Info** tab
   → *Configurations*. Flutter generates `Debug`, `Release`, `Profile`. Duplicate each one
   per flavor so you end up with nine:

   ```
   Debug-dev      Release-dev      Profile-dev
   Debug-staging  Release-staging  Profile-staging
   Debug-prod     Release-prod     Profile-prod
   ```

3. **Add an `.xcconfig` per flavor.** Create `ios/Flutter/dev.xcconfig`,
   `staging.xcconfig`, `prod.xcconfig`. Each includes the matching generated config and
   overrides the bundle id + display name:

   ```
   // ios/Flutter/dev.xcconfig
   #include "Generated.xcconfig"
   PRODUCT_BUNDLE_IDENTIFIER = com.venturo.skeleton.dev
   APP_DISPLAY_NAME = Venturo Dev
   ```

   ```
   // ios/Flutter/staging.xcconfig
   #include "Generated.xcconfig"
   PRODUCT_BUNDLE_IDENTIFIER = com.venturo.skeleton.stg
   APP_DISPLAY_NAME = Venturo Staging
   ```

   ```
   // ios/Flutter/prod.xcconfig
   #include "Generated.xcconfig"
   PRODUCT_BUNDLE_IDENTIFIER = com.venturo.skeleton
   APP_DISPLAY_NAME = Venturo
   ```

   In *Project → Info → Configurations*, set each configuration's config file to the
   matching `.xcconfig` (e.g. all three `*-dev` configurations use `dev.xcconfig`).

4. **Use the variables in Build Settings / Info.plist.** On the **Runner** target →
   *Build Settings*, confirm `Product Bundle Identifier` reads
   `$(PRODUCT_BUNDLE_IDENTIFIER)`. In `ios/Runner/Info.plist` set the display name to the
   xcconfig variable:

   ```xml
   <key>CFBundleDisplayName</key>
   <string>$(APP_DISPLAY_NAME)</string>
   ```

5. **Create one scheme per flavor.** *Product → Scheme → Manage Schemes…* → duplicate
   `Runner` into `dev`, `staging`, `prod`. For each scheme, map every action to the right
   configuration: **Run/Test/Analyze → Debug-<flavor>**, **Profile → Profile-<flavor>**,
   **Archive → Release-<flavor>**. Tick *Shared* so the schemes are committed.

6. **Select the right `GoogleService-Info.plist` per flavor.** Store one plist per flavor
   (e.g. `ios/config/dev/GoogleService-Info.plist`, …) and add a **Run Script** build
   phase to the Runner target (drag it **above** *Compile Sources*) that copies the
   correct one into the bundle:

   ```sh
   # Select the GoogleService-Info.plist for the active flavor.
   # Expects: ios/config/<flavor>/GoogleService-Info.plist
   case "${CONFIGURATION}" in
     *dev*)     ENV=dev ;;
     *staging*) ENV=staging ;;
     *)         ENV=prod ;;
   esac
   cp "${PROJECT_DIR}/config/${ENV}/GoogleService-Info.plist" \
      "${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"
   ```

   Details and the matching Android setup are in `docs/FIREBASE.md`.

7. **Run / build an iOS flavor.** The `--flavor` value matches the **scheme** name:

   ```bash
   flutter run   --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
   flutter build ipa --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
   ```

---

## 4. Run & build commands

Every command needs all three flavor inputs: `--flavor`, `-t lib/main_<flavor>.dart`, and
`--dart-define-from-file=env/<flavor>.json`. The `scripts/` folder wraps these (see
`scripts/README.md`).

### Run (debug)

```bash
flutter run --flavor dev     -t lib/main_dev.dart     --dart-define-from-file=env/dev.json
flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json
flutter run --flavor prod    -t lib/main_prod.dart    --dart-define-from-file=env/prod.json
```

### Release builds (with obfuscation)

`--obfuscate --split-debug-info=...` strips Dart symbols from the binary and writes a
symbol map you must **keep** to de-obfuscate crash reports. See `docs/SECURITY.md`.

```bash
# Android APK (prod)
flutter build apk --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols/prod

# Android App Bundle (prod, for Play Store)
flutter build appbundle --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols/prod

# iOS IPA (prod)
flutter build ipa --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols/prod
```

Swap `prod` → `staging`/`dev` (and the matching `env/*.json` + symbol dir) to build the
other flavors.

---

## See also

- `docs/FIREBASE.md` — per-flavor Firebase setup (`google-services.json` /
  `GoogleService-Info.plist`, FlutterFire per environment).
- `docs/SECURITY.md` — `env/*.json` handling, release signing keys, and obfuscation
  symbol management.
- `README.md` — first-time `flutter create .` setup and the `--dart-define` config table.
