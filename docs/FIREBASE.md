# Firebase (Analytics + Crashlytics)

This skeleton ships with **Firebase Analytics** and **Crashlytics** wired behind
a per-flavor switch. Out of the box Firebase is **disabled**: `lib/firebase_options.dart`
is a placeholder whose `isConfigured` flag is `false`, so the app boots with no
backend and the two services act as no-ops. Follow this guide to make it live.

---

## 1. One-time tooling

```bash
# Firebase CLI (needs Node.js). Then sign in to your Google account.
npm install -g firebase-tools
firebase login

# FlutterFire CLI (the code generator).
dart pub global activate flutterfire_cli
```

Make sure the pub global bin is on your `PATH` (e.g. `~/.pub-cache/bin`, or
`%LOCALAPPDATA%\Pub\Cache\bin` on Windows) so the `flutterfire` command resolves.

## 2. Generate the configuration

From the project root:

```bash
flutterfire configure
```

This **overwrites the placeholder** and produces:

- `lib/firebase_options.dart` — real per-platform `FirebaseOptions` (the
  generated file does **not** contain the `isConfigured` flag; the bootstrap
  treats a missing/false flag as "configured", see step 6).
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`

> Tip: commit the generated `firebase_options.dart`. Treat the
> `google-services.json` / `GoogleService-Info.plist` files per your secret
> policy (they're not real secrets, but many teams keep them out of public repos).

## 3. Per-flavor Firebase apps (dev / staging / prod)

The skeleton uses three flavors: `dev`, `staging`, `prod`. Keep their analytics
and crash data separate by giving **each flavor its own Firebase app** (ideally
its own Firebase **project**, so quotas, DebugView and crash dashboards don't mix).

Run `flutterfire configure` once per flavor and select the matching Firebase
project/apps each time. You can pin the inputs to script it:

```bash
flutterfire configure \
  --project=my-app-dev \
  --android-package-name=com.example.app.dev \
  --ios-bundle-id=com.example.app.dev
```

### Android — per-flavor `google-services.json`

Place each flavor's file under the matching source set; Gradle picks the right
one automatically when you build that flavor:

```
android/app/src/dev/google-services.json
android/app/src/staging/google-services.json
android/app/src/prod/google-services.json
```

(A file in `android/app/google-services.json` acts as the fallback for all
flavors. Per-source-set files take precedence.)

### iOS — per-scheme `GoogleService-Info.plist`

Keep one plist per flavor outside the default location, e.g.:

```
ios/config/dev/GoogleService-Info.plist
ios/config/staging/GoogleService-Info.plist
ios/config/prod/GoogleService-Info.plist
```

Then in Xcode add a **Run Script** build phase (before "Compile Sources") that
copies the correct plist based on the build configuration / scheme:

```bash
# Copy the flavor's GoogleService-Info.plist into the app bundle.
case "${CONFIGURATION}" in
  *Dev*)     PLIST="${SRCROOT}/config/dev/GoogleService-Info.plist" ;;
  *Staging*) PLIST="${SRCROOT}/config/staging/GoogleService-Info.plist" ;;
  *)         PLIST="${SRCROOT}/config/prod/GoogleService-Info.plist" ;;
esac
cp "${PLIST}" "${BUILT_PRODUCTS_DIR}/${PRODUCT_NAME}.app/GoogleService-Info.plist"
```

## 4. Android Gradle plugins

`firebase_analytics` needs the **google-services** plugin; `firebase_crashlytics`
additionally needs the **Crashlytics Gradle plugin** so it can upload mapping
files / native symbols (without it, release stack traces stay obfuscated).

### Groovy DSL (`build.gradle`)

Project-level `android/build.gradle`:

```groovy
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.4.2'
        classpath 'com.google.firebase:firebase-crashlytics-gradle:3.0.2'
    }
}
```

App-level `android/app/build.gradle`:

```groovy
apply plugin: 'com.android.application'
apply plugin: 'com.google.gms.google-services'
apply plugin: 'com.google.firebase.crashlytics'
```

### Kotlin DSL (`build.gradle.kts`)

Project-level `android/build.gradle.kts` (or via the plugins block / version
catalog):

```kotlin
plugins {
    id("com.google.gms.google-services") version "4.4.2" apply false
    id("com.google.firebase.crashlytics") version "3.0.2" apply false
}
```

App-level `android/app/build.gradle.kts`:

```kotlin
plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    id("com.google.firebase.crashlytics")
}
```

> Note: `firebase_crashlytics` requires the Crashlytics Gradle plugin to upload
> the symbol/mapping files. Without it, builds still run but de-obfuscated crash
> reports won't appear in the console (see step 7).

## 5. Dart dependencies

Add to `pubspec.yaml` (versions compatible with Flutter 3.27+ / Dart 3.6+):

```yaml
dependencies:
  firebase_core: ^3.8.0
  firebase_analytics: ^11.3.6
  firebase_crashlytics: ^4.1.6
```

Then `flutter pub get`.

## 6. How it's wired in this app

- **Services** (`lib/app/shared/services/`):
  - `AnalyticsService` wraps `FirebaseAnalytics`.
  - `CrashReportingService` wraps `FirebaseCrashlytics`.
  - Both are permanent `GetxService`s registered in `InitialBinding`, constructed
    with `enabled: FlavorConfig.instance.enableFirebase`. When disabled (or when
    Firebase isn't configured) every method is a safe no-op and Firebase
    failures are swallowed, so call sites never need guards.
- **Automatic screen tracking**: `AnalyticsService.observer` (a
  `FirebaseAnalyticsObserver`, null when disabled) is added to
  `GetMaterialApp.navigatorObservers`.
- **Crash capture** is installed in `bootstrap.dart`:
  - `FlutterError.onError` → `CrashReportingService.recordFlutterError`
    (framework errors).
  - `PlatformDispatcher.instance.onError` → `CrashReportingService.recordError`
    (uncaught async errors).
  - `runApp` runs inside `runZonedGuarded` as a final safety net.
  - `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` is
    only called when Firebase is **enabled** for the flavor **and**
    `DefaultFirebaseOptions.isConfigured` is `true` (the placeholder leaves it
    `false`, so the app skips init until you run `flutterfire configure`).

## 7. Testing & verification

### Force a test crash

```dart
// Fatal native crash (appears under Crashlytics > Crashes):
FirebaseCrashlytics.instance.crash();

// Non-fatal, via our service:
Get.find<CrashReportingService>().recordError(
  Exception('test non-fatal'),
  StackTrace.current,
);
```

Relaunch the app once after a crash — Crashlytics uploads the report on the
**next** start. Reports typically show in the console within a few minutes.

### Analytics DebugView

```bash
# Android
adb shell setprop debug.firebase.analytics.app <your.application.id>
# iOS: add the launch argument -FIRDebugEnabled in the scheme.
```

Then watch **Analytics > DebugView** in the Firebase console for live events.
Standard events can take up to 24h to appear in the normal dashboards.

### De-obfuscating release stack traces

When you build obfuscated release binaries, keep the symbol files and upload
them so Crashlytics can map traces back to source:

```bash
flutter build apk --obfuscate --split-debug-info=build/symbols
# then upload the Dart symbols:
firebase crashlytics:symbols:upload --app=<APP_ID> build/symbols
```

The Crashlytics Gradle plugin (step 4) handles Android NDK/native symbol upload
automatically on release builds.
