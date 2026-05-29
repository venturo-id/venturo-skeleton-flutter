# Run the app in the DEV flavor (debug).
# Requires: Flutter installed, `flutter create .` already run, and env/dev.json
# created from env/dev.json.example. See scripts/README.md and docs/FLAVORS.md.

flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json @args
