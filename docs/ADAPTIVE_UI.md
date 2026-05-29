# Adaptive UI (native Android & iOS look)

The app renders **Material** widgets on Android and **Cupertino** widgets on iOS so it feels
native on each platform, from a single codebase. This is done with a thin custom layer in
`lib/app/global_widgets/adaptive/` — not a third-party package.

## The one switch: `AppPlatform.isCupertino`

Every adaptive decision funnels through `lib/app/core/platform/app_platform.dart`:

```dart
if (AppPlatform.isCupertino) {
  // build Cupertino (iOS) widget
} else {
  // build Material (Android) widget
}
```

**Rule:** UI code must never read `dart:io` `Platform.isIOS`, `defaultTargetPlatform`, or
`GetPlatform.isIOS` directly. Always go through `AppPlatform`. That indirection enables the
runtime override below.

### Runtime platform override (preview iOS on Android)

`AppPlatform.override` can force a look:

- `null`  → follow the real device (default)
- `true`  → force iOS/Cupertino everywhere
- `false` → force Android/Material everywhere

The **Components** tab exposes this (System / iOS / Android chips). Setting it calls
`Get.forceAppUpdate()` so the whole tree rebuilds and re-evaluates `isCupertino`. The choice
is persisted via `StorageService` and restored on launch. This is a dev/QA convenience —
the real platform is still the default.

## What's adaptive

| Concern            | iOS (Cupertino)                     | Android (Material)            | Widget                     |
|--------------------|-------------------------------------|-------------------------------|----------------------------|
| Page shell         | `CupertinoPageScaffold` + nav bar   | `Scaffold` + `AppBar`         | `AdaptiveScaffold`         |
| Bottom nav         | `CupertinoTabBar`                   | `NavigationBar`               | `AdaptiveBottomNav`        |
| Buttons            | `CupertinoButton` feel              | `InkWell` ripple              | `AppButton`                |
| Text field         | `CupertinoTextField`                | `TextField`                   | `AdaptiveTextField`        |
| Search             | `CupertinoSearchTextField`          | rounded `TextField`           | `SearchField`              |
| Switch             | `CupertinoSwitch`                   | `Switch`                      | `AdaptiveSwitch`           |
| Spinner            | `CupertinoActivityIndicator`        | `CircularProgressIndicator`   | `AdaptiveLoader`           |
| Pull to refresh    | Cupertino indicator                 | Material indicator            | `AdaptiveRefresh`          |
| Alert dialog       | `CupertinoAlertDialog`              | `AlertDialog`                 | `AppDialog`                |
| Action sheet       | `CupertinoActionSheet`              | modal list                    | `AppActionSheet`           |
| List row           | `CupertinoListTile`                 | `ListTile`                    | `AdaptiveListTile`         |
| Date / range       | Cupertino pickers in a sheet        | Material calendar dialogs     | `AppDatePicker` / `AppDateRangePicker` |
| Icons              | `CupertinoIcons`                    | `Icons`                       | `AdaptiveIcons`            |

## Two implementation styles (both fine)

1. **Flutter built-in `.adaptive`** — when Flutter already provides it, we use it:
   `Switch.adaptive`, `RefreshIndicator.adaptive`, `CircularProgressIndicator.adaptive`.
   Used inside `AdaptiveSwitch`, `AdaptiveRefresh`, etc.

2. **Manual branch on `AppPlatform.isCupertino`** — when there's no built-in (scaffold/nav
   bar, search field, action sheet, range picker), we build both explicitly.

## App-level setup

- The app uses `GetMaterialApp` (so GetX routing/overlays/snackbars work everywhere) with
  `defaultTransition: Transition.cupertino` for an iOS-style push feel.
- Cupertino widgets pick up colors from our theme tokens (`AppColors`) so the two styles stay
  visually consistent (same brand color, radius, spacing).

## Adding a new adaptive widget

1. Create it in `global_widgets/adaptive/` (primitive) or the relevant group (composed).
2. Branch once on `AppPlatform.isCupertino`; return the Cupertino widget in one path and the
   Material widget in the other. Keep the **public API identical** across both.
3. Pull colors/sizes/text from `AppColors` / `AppSizes` / `context.textTheme` so both looks
   match the theme (including dark mode via `context.isDarkMode`).
4. If it has a glyph, add it to `AdaptiveIcons` instead of hard-coding `Icons.*`.
5. Add a demo to the Components gallery and a row to the table above.

### Skeleton

```dart
class AdaptiveThing extends StatelessWidget {
  final ...;
  const AdaptiveThing({super.key, ...});

  @override
  Widget build(BuildContext context) {
    if (AppPlatform.isCupertino) {
      return Cupertino...(...);   // iOS
    }
    return Material...(...);      // Android
  }
}
```
