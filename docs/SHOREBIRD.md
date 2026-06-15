# Shorebird (code push / OTA)

[Shorebird](https://shorebird.dev) is a code-push service for Flutter: ship a
new Dart bundle to installed apps without going through the Play Store or App
Store review. You cut a **release** once per store submission, then publish
**patches** against that release to fix bugs or tweak behaviour.

The skeleton ships a placeholder `shorebird.yaml` at the repo root. The CLI is a
build tool, but the `shorebird_code_push` Dart package is also included to enable
**runtime update checking**: `UpdateService` (registered in `bootstrap.dart`) checks
for a new patch 3 seconds after app start, downloads it silently, and shows a
snackbar asking the user to restart.

> **What can be patched.** Patches are **Dart-only**. You cannot patch native
> code (Android/iOS), plugin upgrades that change native code, the Flutter
> engine version, the Dart SDK version, or anything in `android/` / `ios/`. If
> any of those change, ship a new full release through the store.

---

## 1. Install the CLI

```bash
brew install shorebird-cli/shorebird/shorebird
# or, without Homebrew:
curl --proto '=https' --tlsv1.2 -sSf https://raw.githubusercontent.com/shorebirdtech/install/main/install.sh | bash
```

Confirm the CLI resolves:

```bash
shorebird --version
shorebird doctor
```

## 2. First-time setup

From the repo root:

```bash
shorebird login
shorebird init           # populates app_id in shorebird.yaml
shorebird account create-paid   # only if your account needs a paid plan
```

`shorebird init` overwrites the `app_id: REPLACE_ME_RUN_shorebird_init`
placeholder in `shorebird.yaml` with a real id tied to your Shorebird account.
Commit the updated `shorebird.yaml`.

> If you support multiple stores or want fully separate update channels for
> `dev`/`staging`/`prod`, create one Shorebird app per flavor and keep their
> ids in flavor-specific yaml files (e.g. `shorebird-dev.yaml`) selected at
> build time via `--flavor`. For most teams a single `app_id` plus per-flavor
> releases (next section) is enough.

## 3. Per-flavor release + patch

Shorebird wraps `flutter build`, so every command uses the same three flavor
inputs as the rest of this project: `--flavor`, `-t lib/main_<flavor>.dart`,
and `--dart-define-from-file=env/<flavor>.json` (see `docs/FLAVORS.md`).

### Cut a release (once per store submission)

```bash
shorebird release android --flavor dev     -t lib/main_dev.dart     --dart-define-from-file=env/dev.json
shorebird release android --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json
shorebird release android --flavor prod    -t lib/main_prod.dart    --dart-define-from-file=env/prod.json

shorebird release ios --flavor dev     -t lib/main_dev.dart     --dart-define-from-file=env/dev.json
shorebird release ios --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json
shorebird release ios --flavor prod    -t lib/main_prod.dart    --dart-define-from-file=env/prod.json
```

Upload the produced artifact (`.aab` / `.ipa`) to the relevant store. Every
device that installs this build is now eligible to receive patches against it.

### Publish a patch (Dart-only bug fix)

```bash
shorebird patch android --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
shorebird patch ios     --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Swap `prod` for `staging` or `dev` and the matching env file to patch the
other flavors.

## 4. Obfuscation

Match the obfuscation flags from the release command in `CLAUDE.md` so the
Dart symbols in the patch line up with the ones in the release. Keep the
`build/symbols/<flavor>` directory — Shorebird needs it to de-obfuscate patch
stack traces, the same way Crashlytics does (see `docs/FIREBASE.md`).

```bash
shorebird release android --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols/prod

shorebird patch android --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols/prod
```

Use the same flags (and the same `build/symbols/<flavor>` path) for `ios`.

## 5. CI

Authenticate non-interactively by exporting a token instead of running
`shorebird login`:

```bash
export SHOREBIRD_TOKEN=<token from `shorebird login:ci`>
shorebird patch android --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
```

Generate the token once locally with `shorebird login:ci` and store it as a
masked secret (`SHOREBIRD_TOKEN`) in your CI provider. The CLI picks it up
automatically when the env var is set.

## 6. Troubleshooting

- **`Patch contained native code changes`** — you (or a `pubspec.yaml`
  upgrade) changed Android/iOS code, a plugin's native side, the Flutter
  engine, or the Dart SDK. Patches cannot ship native deltas. Cut a new
  **release** (`shorebird release …`) and submit it to the store instead.
- **`app_id` not found** — the placeholder in `shorebird.yaml` is still in
  place. Run `shorebird init` and commit the updated file.
- **Patch installed but device not updated** — patches apply on the **next**
  cold start after download. Force-quit and relaunch the app.

---

## See also

- `docs/FLAVORS.md` — the `--flavor` + `-t` + `--dart-define-from-file` pattern
  used by every command above.
- `docs/SECURITY.md` — obfuscation symbol management and what belongs in
  `env/*.json`.
- `docs/FIREBASE.md` — Crashlytics setup, including symbol upload for
  de-obfuscated stack traces.
