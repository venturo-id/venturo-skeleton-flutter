import 'dart:ui';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:venturo_skeleton/app/core/constants/storage_keys.dart';

class AppLocale {
  final String code; // e.g. 'en'
  final String label; // e.g. 'English'
  final String nativeLabel; // e.g. 'English'
  final String flag; // emoji flag

  const AppLocale({
    required this.code,
    required this.label,
    required this.nativeLabel,
    required this.flag,
  });

  Locale get locale => Locale(code);
}

/// Owns the current app locale. Reading uses [GetX].locale; writing goes
/// through [setLocale] so the choice is persisted.
class LocaleService extends GetxService {
  static const List<AppLocale> supported = [
    AppLocale(code: 'en', label: 'English', nativeLabel: 'English', flag: '🇬🇧'),
    AppLocale(
      code: 'id',
      label: 'Indonesian',
      nativeLabel: 'Bahasa Indonesia',
      flag: '🇮🇩',
    ),
    AppLocale(code: 'ja', label: 'Japanese', nativeLabel: '日本語', flag: '🇯🇵'),
  ];

  static AppLocale get fallback => supported[0];

  final GetStorage _box;
  late final Rx<AppLocale> current;

  LocaleService(this._box);

  @override
  void onInit() {
    super.onInit();
    final code = _box.read<String>(StorageKeys.locale) ?? fallback.code;
    current = _findByCode(code).obs;
  }

  static AppLocale _findByCode(String code) => supported.firstWhere(
    (l) => l.code == code,
    orElse: () => fallback,
  );

  Future<void> setLocale(String code) async {
    final next = _findByCode(code);
    current.value = next;
    await _box.write(StorageKeys.locale, code);
    Get.updateLocale(next.locale);
  }
}
