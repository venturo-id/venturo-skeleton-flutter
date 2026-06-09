import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/data/feature_catalog.dart';
import 'package:venturo_skeleton/app/modules/feature_gallery/models/feature_entry.dart';

class FeatureGalleryController extends BaseController {
  List<FeatureEntry> get entries => FeatureCatalog.entries;
}
