/// Keys used with [StorageService] (get_storage). Centralised so we never have
/// two different string literals pointing at the same stored value.
class StorageKeys {
  StorageKeys._();

  // NOTE: auth tokens are NOT stored here — see SecureStorageService.
  static const String user = 'user';
  static const String themeMode = 'theme_mode'; // 'light' | 'dark' | 'system'
  static const String platformOverride = 'platform_override'; // for the demo
  static const String onboardingDone = 'onboarding_done';

  // Feature-gallery preferences
  static const String themePresetId = 'theme_preset_id';
  static const String fontFamily = 'font_family';
  static const String fontScale = 'font_scale';
  static const String locale = 'locale';
  static const String biometricEnabled = 'biometric_enabled';
}
