import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/bootstrap.dart';

/// Entry point for the STAGING flavor.
/// Run: flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json
Future<void> main() => bootstrap(Flavor.staging);
