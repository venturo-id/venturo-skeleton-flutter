import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/bootstrap.dart';

/// Entry point for the PROD flavor.
/// Run: flutter run --flavor prod -t lib/main_prod.dart --dart-define-from-file=env/prod.json
Future<void> main() => bootstrap(Flavor.prod);
