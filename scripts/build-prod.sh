#!/usr/bin/env bash
# Build release artifacts for the PROD flavor: App Bundle (.aab) + APK.
# Uses Dart obfuscation; symbol maps are written to build/symbols/prod and MUST be
# kept to de-obfuscate future crash reports (see docs/SECURITY.md).
# Requires: Flutter installed, `flutter create .` already run, env/prod.json created
# from env/prod.json.example, and release signing configured. See scripts/README.md.
set -euo pipefail

flutter build appbundle --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols/prod

flutter build apk --flavor prod -t lib/main_prod.dart \
  --dart-define-from-file=env/prod.json \
  --obfuscate --split-debug-info=build/symbols/prod
