import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:venturo_skeleton/app/core/constants/storage_keys.dart';

class FontFamilyOption {
  final String id;
  final String label;
  // null = use platform default (San Francisco on iOS, Roboto on Android).
  final String? family;

  const FontFamilyOption({
    required this.id,
    required this.label,
    required this.family,
  });
}

/// Stores the user-selected font family + text scale. The MaterialApp listens
/// to [scale] and [familyId] (via Obx) to rebuild the theme.
class TypographyService extends GetxService {
  static const List<FontFamilyOption> families = [
    FontFamilyOption(id: 'system', label: 'System default', family: null),
    // These rely on the OS shipping the font (or the user replacing them later
    // via pubspec assets). Keeping it asset-free keeps the demo lightweight.
    FontFamilyOption(id: 'serif', label: 'Serif', family: 'serif'),
    FontFamilyOption(id: 'mono', label: 'Monospace', family: 'monospace'),
  ];

  static const double minScale = 0.85;
  static const double maxScale = 1.40;
  static const double defaultScale = 1.0;

  final GetStorage _box;
  late final Rx<FontFamilyOption> family;
  late final RxDouble scale;

  TypographyService(this._box);

  @override
  void onInit() {
    super.onInit();
    final id = _box.read<String>(StorageKeys.fontFamily) ?? families.first.id;
    family = _findFamily(id).obs;
    final stored = _box.read<num>(StorageKeys.fontScale)?.toDouble();
    scale = (stored ?? defaultScale).clamp(minScale, maxScale).obs;
  }

  FontFamilyOption _findFamily(String id) =>
      families.firstWhere((f) => f.id == id, orElse: () => families.first);

  Future<void> setFamily(String id) async {
    family.value = _findFamily(id);
    await _box.write(StorageKeys.fontFamily, id);
  }

  Future<void> setScale(double value) async {
    final clamped = value.clamp(minScale, maxScale);
    scale.value = clamped;
    await _box.write(StorageKeys.fontScale, clamped);
  }
}
