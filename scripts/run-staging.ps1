# Run the app in the STAGING flavor (debug).
# Requires: Flutter installed, `flutter create .` already run, and env/staging.json
# created from env/staging.json.example. See scripts/README.md and docs/FLAVORS.md.

flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json @args
