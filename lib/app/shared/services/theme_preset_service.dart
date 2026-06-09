import 'dart:ui';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:venturo_skeleton/app/core/constants/storage_keys.dart';
import 'package:venturo_skeleton/app/core/theme/app_colors.dart';

/// A named color preset the user can pick from the Color Palette demo.
class ThemePreset {
  final String id;
  final String label;
  final Color primary;
  final Color secondary;

  const ThemePreset({
    required this.id,
    required this.label,
    required this.primary,
    required this.secondary,
  });
}

/// Holds the currently selected color preset and writes it to local storage.
/// Reactive — listen to [presetId] from a controller to rebuild the theme via
/// `Get.changeTheme(...)`. Registered as a permanent [GetxService] in
/// [InitialBinding].
class ThemePresetService extends GetxService {
  static const List<ThemePreset> presets = [
    ThemePreset(
      id: 'venturo',
      label: 'Venturo',
      primary: AppColors.primary,
      secondary: AppColors.secondary,
    ),
    ThemePreset(
      id: 'sunset',
      label: 'Sunset',
      primary: Color(0xFFEA580C),
      secondary: Color(0xFFDB2777),
    ),
    ThemePreset(
      id: 'forest',
      label: 'Forest',
      primary: Color(0xFF15803D),
      secondary: Color(0xFF0891B2),
    ),
    ThemePreset(
      id: 'midnight',
      label: 'Midnight',
      primary: Color(0xFF4F46E5),
      secondary: Color(0xFF8B5CF6),
    ),
    ThemePreset(
      id: 'rose',
      label: 'Rose',
      primary: Color(0xFFE11D48),
      secondary: Color(0xFFF59E0B),
    ),
    ThemePreset(
      id: 'mono',
      label: 'Mono',
      primary: Color(0xFF111827),
      secondary: Color(0xFF4B5563),
    ),
  ];

  final GetStorage _box;
  late final Rx<ThemePreset> current;

  ThemePresetService(this._box);

  @override
  void onInit() {
    super.onInit();
    final id = _box.read<String>(StorageKeys.themePresetId) ?? presets.first.id;
    current = _findById(id).obs;
  }

  static ThemePreset _findById(String id) =>
      presets.firstWhere((p) => p.id == id, orElse: () => presets.first);

  Future<void> select(String id) async {
    current.value = _findById(id);
    await _box.write(StorageKeys.themePresetId, id);
  }
}
