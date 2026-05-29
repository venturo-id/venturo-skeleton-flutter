import 'package:flutter/foundation.dart';
import 'package:get/get.dart';

/// Single source of truth for "should this widget render the iOS (Cupertino)
/// look or the Android (Material) look?".
///
/// Every adaptive widget asks [AppPlatform.isCupertino] — they NEVER call
/// `Platform.isIOS` or `GetPlatform.isIOS` directly. That indirection lets the
/// Components Gallery force a platform at runtime so you can preview the iOS UI
/// on an Android device (and vice-versa) without restarting.
class AppPlatform {
  AppPlatform._();

  /// null  -> follow the real device platform.
  /// true  -> force the Cupertino (iOS) look everywhere.
  /// false -> force the Material (Android) look everywhere.
  static bool? _override;

  static bool? get override => _override;

  /// Set the forced look. The caller is responsible for triggering a rebuild
  /// (e.g. `Get.forceAppUpdate()`); see PlatformController in the gallery.
  static set override(bool? value) => _override = value;

  /// True when widgets should render the Apple/Cupertino style.
  static bool get isCupertino {
    if (_override != null) return _override!;
    return defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS;
  }

  /// True when widgets should render the Material style.
  static bool get isMaterial => !isCupertino;

  /// The *real* device platform, ignoring any override. Use for analytics or
  /// platform-channel decisions, not for styling.
  static bool get isRealIOS => GetPlatform.isIOS;
  static bool get isRealAndroid => GetPlatform.isAndroid;
}
