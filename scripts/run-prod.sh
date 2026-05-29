#!/usr/bin/env bash
# Run the app in the PROD flavor (debug).
# Requires: Flutter installed, `flutter create .` already run, and env/prod.json
# created from env/prod.json.example. See scripts/README.md and docs/FLAVORS.md.
set -euo pipefail

flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json "$@"
