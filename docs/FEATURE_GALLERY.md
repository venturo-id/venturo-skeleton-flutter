# Feature gallery

A second tab in the home screen — `Features` — hosts 17 production-ready
feature demos. Each demo lives under
`lib/app/modules/gallery_features/<feature>/` and follows the same
GetX MVC pattern as the rest of the skeleton (Controller → Repository if needed,
View uses `AdaptiveScaffold`, Binding lazily registers the controller).

The catalog is in `lib/app/modules/feature_gallery/data/feature_catalog.dart`
— add a new entry there to surface a new demo on the index page.

## The 17 demos

| # | Feature | Module | Route |
|---|---|---|---|
| 1 | Color palette | `color_palette` | `Routes.colorPalette` |
| 2 | Dynamic font | `dynamic_font` | `Routes.dynamicFont` |
| 3 | Multi-language | `i18n` | `Routes.i18n` |
| 4 | Social + biometric auth | `social_auth` | `Routes.socialAuth` |
| 5 | Field validation | `field_validation` | `Routes.fieldValidation` |
| 6 | Image upload + DnD | `image_upload` | `Routes.imageUpload` |
| 7 | Multi-file upload | `multi_file_upload` | `Routes.multiFileUpload` |
| 8 | Media player (MP4 + HLS) | `media_player` | `Routes.mediaPlayer` |
| 9 | Select search | `select_search` | `Routes.selectSearch` |
| 10 | Load more | `loadmore` | `Routes.loadmore` |
| 11 | Webview | `webview` | `Routes.webview` |
| 12 | Security | `security` | `Routes.security` |
| 13 | Image crop | `image_crop` | `Routes.imageCrop` |
| 14 | Floating action button | `floating_action_button` | `Routes.floatingActionButton` |
| 15 | Swipe actions | `swipe_actions` | `Routes.swipeActions` |
| 16 | Charts (line / bar / pie) | `chart` | `Routes.chart` |
| 17 | Icon picker | `icon_picker` | `Routes.iconPicker` |

## Shared services backing the demos

Color palette, dynamic font, and i18n share three services registered as
permanent in `bootstrap()`:

- `ThemePresetService` — owns `Rx<ThemePreset> current`. `VenturoApp` reads it
  inside an `Obx` so the theme rebuilds when the user picks a preset.
- `TypographyService` — owns `Rx<FontFamilyOption> family` and `RxDouble scale`.
  Wires through `AppTheme.light/dark(fontFamily, fontScale)`.
- `LocaleService` — owns `Rx<AppLocale> current`. Calling `setLocale(code)`
  persists the choice and updates `Get.locale`. Strings are loaded from
  `lib/app/core/i18n/app_translations.dart` (`AppTranslations`).

## Native setup required per demo

These are wired but need platform configuration before they work on a real
device. The Dart code is in place and degrades gracefully when the native
side is missing.

### Sign in with Google
- iOS: add `GoogleService-Info.plist` and `URL types → URL schemes` with the
  reversed client ID.
- Android: configure the SHA-1 fingerprint on the Firebase / GCP project.
- See `package:google_sign_in` README.

### Sign in with Apple
- Enable the *Sign In with Apple* capability in Xcode → Signing & Capabilities.
- Requires a paid Apple Developer account.
- iOS only (the demo button is shown on Android too but the call will fail).

### Biometric (`local_auth`)
- iOS: add `NSFaceIDUsageDescription` to `Info.plist`.
- Android: extend `FlutterFragmentActivity` (default `FlutterActivity` doesn't
  work with biometric prompt) in `MainActivity.kt`.

### Image picker + cropper
- iOS: add `NSPhotoLibraryUsageDescription` and `NSCameraUsageDescription`.
- Android: `image_picker` handles permissions automatically on API 33+;
  for older targets see the plugin README.

### Webview
- Android: `INTERNET` permission is added by the plugin.
- iOS: `WKWebView` is enabled by default.

### Video player + Chewie
- iOS: add `<key>NSAppTransportSecurity</key>` for non-HTTPS demo streams or
  use the included HTTPS-only HLS URL.
- HLS playback over the iOS simulator can be flaky — test on a real device.

### Super drag and drop (image upload demo)
- iOS picks up screenshot drops automatically.
- Android requires API 24+ and uses the system drag-and-drop. The demo loads
  the same DropRegion on both platforms.

## Known issues

### Android build fails with `irondash_engine_context` on Gradle 9

`super_drag_and_drop` pulls in `irondash_engine_context`, whose Cargokit
Gradle script calls `project.exec()` — removed in Gradle 9.x. Symptom:

```
> Could not find method exec() for arguments [...] on project ':irondash_engine_context'
```

Workarounds (pick one):

1. **Downgrade Gradle for the project to 8.10.2** and bump AGP to 8.7 in
   `android/settings.gradle.kts`. Simplest fix while waiting for the upstream
   patch. The skeleton ships with Gradle 9.1.0 + AGP 9.0.1 because newer
   plugins generally require them.
2. **Skip the demo on Android** — wrap the `DropRegion` in
   `if (Platform.isIOS) ...` and fall back to the camera/gallery picker on
   Android. The drag-from-screenshot UX is iOS-specific anyway.
3. **Patch `cargokit/gradle/plugin.gradle`** in your pub cache: replace
   `project.exec { ... }` with a `providers.exec(...)` variant. Brittle —
   gets wiped when the cache is cleared.

iOS builds are unaffected.

## Pattern reminders

- Controllers extend `BaseController`, use `runGuarded` / `runAction`.
- Views extend `GetView<TheController>` and use `AdaptiveScaffold`.
- New text goes in `AppTranslations` (`'key'.tr`), not `AppStrings`.
- New colors go through `AppColors`, sizes through `AppSizes`.
- Storage keys live in `StorageKeys`.

When in doubt re-read `docs/PATTERNS.md` and `docs/ADD_FEATURE.md`.
