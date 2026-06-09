# Security Guide

How this skeleton handles secrets, hardens release builds, and what you must do
before shipping. Read this alongside `docs/PATTERNS.md`. The golden rule:
**nothing truly secret belongs in the client binary.** Anything shipped to a
device can be extracted with enough effort — the client app is a public
artifact. Real credentials live on your server.

---

## 1. Secrets at build time (`--dart-define-from-file`)

Never hardcode API keys, DSNs, or base URLs as Dart string literals. Pass them
in at build time and read them with `String.fromEnvironment`:

```dart
// Compile-time constant, tree-shaken into the binary.
const apiKey = String.fromEnvironment('API_KEY');
const sentryDsn = String.fromEnvironment('SENTRY_DSN');
```

Provide the values via a per-flavor JSON file:

```sh
flutter run        --dart-define-from-file=env/dev.json
flutter build apk  --dart-define-from-file=env/prod.json
```

Repo layout (see `env/`):

- `env/dev.json.example`, `env/staging.json.example`, `env/prod.json.example` —
  **committed** templates. Copy each to `env/<flavor>.json` and fill in real
  values.
- `env/dev.json`, `env/staging.json`, `env/prod.json` — **gitignored** (real
  values, including the `API_KEY` / `SENTRY_DSN` placeholders shown in the
  templates). Never commit these.

```sh
cp env/dev.json.example     env/dev.json
cp env/staging.json.example env/staging.json
cp env/prod.json.example    env/prod.json
```

> JSON has no comment syntax, so the templates only contain clean keys. This
> file is the documentation for them: `ENV`, `BASE_URL`, `USE_MOCK`, plus
> example secret placeholders (`API_KEY`, `SENTRY_DSN`).

**Important — `--dart-define` is NOT encryption.** The values are embedded in
the compiled binary as constants. They are convenient for *configuration* and
*low-sensitivity* keys (a public client ID, a Sentry DSN, a base URL), but a
determined attacker can still extract them from the APK/IPA. Truly secret
credentials (private API signing keys, third-party server secrets) must stay
**server-side** and never reach the device.

---

## 2. Secrets at runtime (`SecureStorageService`)

Use `lib/app/shared/services/secure_storage_service.dart` for anything sensitive
that you persist at runtime — primarily **auth tokens**. It is backed by the
**iOS Keychain** and Android **EncryptedSharedPreferences/Keystore**.

- **Do** store: access tokens, refresh tokens, session secrets.
- **Do NOT** store sensitive data in `get_storage` / `SharedPreferences`
  (`StorageService`). Those are plaintext on disk and are for non-sensitive
  values only (theme mode, onboarding flag, UI prefs).

`flutter_secure_storage` is async, but the Dio auth interceptor needs a *sync*
token getter on every request. `SecureStorageService` solves this with an
in-memory cache hydrated once at startup via `init()` (call it in bootstrap
before `runApp`); reads afterwards are synchronous.

---

## 3. Code obfuscation

Ship release builds obfuscated and keep the symbol files to de-obfuscate crash
reports (e.g. Crashlytics / Sentry stack traces):

```sh
flutter build apk       --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build appbundle --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
flutter build ipa       --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

- `build/symbols/` is **gitignored** (already covered). Archive it from CI per
  release — without it, a production stack trace is unreadable.
- Obfuscation raises the bar for reverse engineering; it does not make embedded
  secrets safe (see §1).

---

## 4. Android release hardening

### 4.1 Signing config (`key.properties`)

Create `android/key.properties` (gitignored — covered by `.gitignore`) and a
committed `android/key.properties.example` for the team:

```properties
# android/key.properties.example  (commit this; fill real values in key.properties)
storePassword=CHANGE_ME
keyPassword=CHANGE_ME
keyAlias=upload
storeFile=/abs/path/to/upload-keystore.jks
```

Wire it into `android/app/build.gradle`:

```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}
```

The keystore itself (`*.jks` / `*.keystore`) and `key.properties` are both
gitignored. Never commit them.

### 4.2 ProGuard / R8 rules

Create `android/app/proguard-rules.pro`:

```proguard
# ---- Flutter engine ----
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.**  { *; }
-keep class io.flutter.util.**  { *; }
-keep class io.flutter.view.**  { *; }
-keep class io.flutter.**  { *; }
-keep class io.flutter.plugins.**  { *; }
-dontwarn io.flutter.embedding.**

# ---- GetX ----
# GetX is reflection-free, so no keep rules are strictly required. Keep the
# package quiet against R8 warnings just in case.
-dontwarn get.**

# ---- Gson / JSON model (only if you use Gson on the native side) ----
# Keep field names of model classes from being renamed.
# -keep class com.venturo.skeleton.models.** { <fields>; }
-keepattributes Signature
-keepattributes *Annotation*
-keepclassmembers,allowobfuscation class * {
  @com.google.gson.annotations.SerializedName <fields>;
}

# ---- flutter_secure_storage ----
-keep class androidx.security.crypto.** { *; }

# ---- Firebase / Crashlytics (only if these plugins are present) ----
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.firebase.**
-dontwarn com.google.android.gms.**
-keepattributes SourceFile,LineNumberTable   # readable Crashlytics traces
-keep public class * extends java.lang.Exception
```

### 4.3 Block cleartext traffic + network security config

In `android/app/src/main/AndroidManifest.xml`, on the `<application>` tag:

```xml
<application
    android:usesCleartextTraffic="false"
    android:networkSecurityConfig="@xml/network_security_config"
    ... >
```

Create `android/app/src/main/res/xml/network_security_config.xml`:

```xml
<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <!-- HTTPS only; no plaintext HTTP anywhere in release. -->
    <base-config cleartextTrafficPermitted="false">
        <trust-anchors>
            <certificates src="system" />
        </trust-anchors>
    </base-config>

    <!-- For local dev against an http:// emulator host, add a debug-only
         override (NOT shipped in release):
    <debug-overrides>
        <trust-anchors>
            <certificates src="system" />
            <certificates src="user" />
        </trust-anchors>
    </debug-overrides>
    -->
</network-security-config>
```

> You can also pin certificates declaratively here with `<pin-set>`, but the
> Dart-side `CertificatePinning` helper (§6) is portable across iOS/Android and
> easier to rotate via an app update.

---

## 5. iOS

- **Keychain accessibility**: `SecureStorageService` uses
  `KeychainAccessibility.first_unlock_this_device` — items are readable after
  the first unlock following a boot and never leave the device (excluded from
  iCloud/iTunes backups). Tighten to `passcode` if you require the device to
  have a passcode set.
- **Never commit secrets in plists.** No API keys in `Info.plist`; no
  `GoogleService-Info.plist` in git (gitignored).
- **App Transport Security** stays ON. Do not add a blanket
  `NSAllowsArbitraryLoads = true`. If you must reach a specific non-HTTPS host
  during development, scope it under `NSExceptionDomains` only.

---

## 6. Certificate pinning (opt-in)

`lib/app/core/network/certificate_pinning.dart` adds SHA-256 pinning to the Dio
client. It is **opt-in**: an empty fingerprint list (the default) disables it,
so the skeleton ships safe-by-default and you enable pinning once you own the
server certificates. It is also skipped on web.

```dart
CertificatePinning.apply(
  dioClient.dio,
  allowedSha256: const [
    // Leaf or intermediate cert fingerprints (hex, colons optional).
    'AB:CD:EF:...:12',
    'FE:DC:BA:...:34', // backup/next cert so rotation doesn't brick the app
  ],
);
```

Get a server's SHA-256 fingerprint (DER):

```sh
openssl s_client -connect api.example.com:443 -servername api.example.com \
  < /dev/null 2>/dev/null \
  | openssl x509 -outform DER \
  | openssl dgst -sha256
```

Pin at least two certificates (current + backup) and roll the pin set via an app
update *before* the old certificate expires, or you will lock users out.

---

## 7. Miscellaneous hygiene

- **Logging**: `AppLogger` (`lib/app/core/utils/logger.dart`) already no-ops in
  release (`kDebugMode` guards). Never use `print`. Don't log tokens, full
  request/response bodies, or PII even in debug.
- **Dependency hygiene**: run `flutter pub outdated` and review transitive deps
  before release; pin versions; prefer well-maintained packages. Run
  `flutter pub get` only against trusted sources.
- **Root / jailbreak detection** (optional, defense in depth): consider
  packages like `flutter_jailbreak_detection` or `freerasp` if your threat model
  warrants it. Treat detection as a signal, not a guarantee.
- **Never commit** `google-services.json`, `GoogleService-Info.plist`,
  keystores (`*.jks` / `*.keystore`), `key.properties`, `*.pem`, or real
  `env/*.json`. All are covered by the repo `.gitignore` — keep it that way.
- **`lib/firebase_options.dart`** embeds Firebase API keys. The `.gitignore`
  excludes it by default (regenerate with `flutterfire configure` or inject in
  CI). If your Firebase keys are public/non-sensitive and you prefer to commit
  it, remove that line from `.gitignore` deliberately.
