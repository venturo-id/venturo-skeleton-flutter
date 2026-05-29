import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/bootstrap.dart';

/// Entry point for the DEV flavor.
/// Run: flutter run --flavor dev -t lib/main_dev.dart --dart-define-from-file=env/dev.json
Future<void> main() => bootstrap(Flavor.dev);
