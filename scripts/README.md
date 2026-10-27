# Convenience scripts

Thin wrappers around the flavored `flutter run` / `flutter build` commands documented in
`docs/FLAVORS.md`. Each flavor is pinned to its entry point (`lib/main_<flavor>.dart`),
its native flavor (`--flavor <flavor>`), and its config file
(`--dart-define-from-file=env/<flavor>.json`).

| Script             | What it does                                                        |
|--------------------|---------------------------------------------------------------------|
| `run-dev.*`        | Run the **dev** flavor in debug.                                    |
| `run-staging.*`    | Run the **staging** flavor in debug.                               |
| `run-prod.*`       | Run the **prod** flavor in debug.                                  |
| `build-prod.*`     | Release **App Bundle + APK** for prod, obfuscated (symbols in `build/symbols/prod`). |

Checks used by `make check` and CI (bash; see the root README, section "Checks"):
`changed-files.sh`, `check-analyze.sh`, `check-format.sh`, `check-thresholds.sh`,
`check-changelog.sh`, `check-doc-sync.sh`, `firebase-options-stub.sh`.

Each run/build script comes in two forms: `*.ps1` (PowerShell, Windows) and `*.sh` (bash, macOS/Linux).
The `run-*` scripts forward extra arguments, so you can append flags, e.g.
`./scripts/run-dev.sh -d chrome` or `.\scripts\run-dev.ps1 -d emulator-5554`.

## Before you run them

1. **Flutter must be installed** and on your `PATH` (`flutter --version`).
2. **Generate the native folders once** (they are not committed):
   ```bash
   flutter create --project-name venturo_skeleton --org com.venturo.skeleton .
   flutter pub get
   ```
   then apply the Android/iOS flavor config from `docs/FLAVORS.md`.
3. **Create the env files** from their committed examples:
   ```bash
   cp env/dev.json.example     env/dev.json
   cp env/staging.json.example env/staging.json
   cp env/prod.json.example    env/prod.json
   ```
4. For `build-prod`, configure **release signing** as well (see `docs/SECURITY.md`).

## Usage

```bash
# macOS / Linux (make executable once: chmod +x scripts/*.sh)
./scripts/run-dev.sh
./scripts/build-prod.sh
```

```powershell
# Windows
.\scripts\run-dev.ps1
.\scripts\build-prod.ps1
```
