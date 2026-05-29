import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/bootstrap.dart';

/// Default entry point (`flutter run` with no `-t`) → dev flavor.
/// For an explicit flavor use the dedicated entry points + `--flavor`:
///   flutter run --flavor dev     -t lib/main_dev.dart     --dart-define-from-file=env/dev.json
///   flutter run --flavor staging -t lib/main_staging.dart --dart-define-from-file=env/staging.json
///   flutter run --flavor prod    -t lib/main_prod.dart    --dart-define-from-file=env/prod.json
Future<void> main() => bootstrap(Flavor.dev);
