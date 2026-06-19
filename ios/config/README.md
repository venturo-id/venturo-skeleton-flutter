# iOS Firebase Per-Flavor Config

## Folder structure

```
ios/
  config/
    dev/
      GoogleService-Info.plist   ← placeholder; replace after Firebase registration
      README.md                  ← registration instructions
    staging/
      GoogleService-Info.plist   ← placeholder; replace after Firebase registration
    prod/
      GoogleService-Info.plist   ← copy of the original ios/Runner/GoogleService-Info.plist
  scripts/
    copy_firebase_plist.sh       ← Run Script that picks the right plist at build time
```

## Dev / Staging plists are placeholders

The `dev` and `staging` plists ship with dummy `GOOGLE_APP_ID` and `API_KEY` values.
They will cause Firebase to fail at runtime until you replace them with real files from
the Firebase Console. See `ios/config/dev/README.md` for the registration steps; repeat
for staging using bundle ID `com.venturo.skeleton.stg`.

## Why bundle IDs are not changed in project.pbxproj

The `ios/Runner.xcodeproj/project.pbxproj` currently only has the standard Xcode build
configurations: **Debug**, **Profile**, and **Release**. There are no per-flavor
configurations (e.g. `Debug-Dev`, `Debug-Staging`), so the correct per-flavor bundle ID
cannot be set automatically.

You must create per-flavor Xcode configurations manually:

1. Open `ios/Runner.xcodeproj` in Xcode.
2. Select the project (top of the navigator) → **Info** tab → **Configurations**.
3. Click **+** → **Duplicate "Debug" Configuration** → name it `Debug-Dev`.
4. Repeat for `Debug-Staging`, `Release-Dev`, `Release-Staging`, `Profile-Dev`, `Profile-Staging`.
5. For each new configuration, set `PRODUCT_BUNDLE_IDENTIFIER` in the Runner target's
   **Build Settings**:
   - `*-Dev`     → `com.venturo.skeleton.dev`
   - `*-Staging` → `com.venturo.skeleton.stg`
   - `Release` / `Profile` / original `Debug` → `com.venturo.skeleton`
6. Map each Flutter flavor to the corresponding Xcode configuration in
   `ios/Flutter/` xcconfig files or via the scheme's Build Configuration dropdown.

## Adding the Run Script in Xcode

After creating the per-flavor configurations, wire up the copy script so the correct
plist lands in the app bundle at build time:

1. In Xcode, select the **Runner** target → **Build Phases** tab.
2. Click **+** → **New Run Script Phase**.
3. Drag the new phase **above** the "Copy Bundle Resources" phase.
4. Paste the following into the script box (leave "Shell" as `/bin/sh`):

```bash
"${SRCROOT}/scripts/copy_firebase_plist.sh"
```

5. Uncheck "Based on dependency analysis" so it always runs.
6. Optionally name the phase "Copy Firebase Plist".

The script (`ios/scripts/copy_firebase_plist.sh`) reads the `CONFIGURATION` environment
variable Xcode sets at build time and copies from:

| Configuration matches | Source plist |
|-----------------------|--------------|
| `*Dev*`               | `ios/config/dev/GoogleService-Info.plist` |
| `*Staging*`           | `ios/config/staging/GoogleService-Info.plist` |
| anything else         | `ios/config/prod/GoogleService-Info.plist` |

Do **not** commit real Firebase API keys for dev/staging to version control. After
obtaining the real plists from the Firebase Console, add them to `.gitignore`:

```
ios/config/dev/GoogleService-Info.plist
ios/config/staging/GoogleService-Info.plist
```
