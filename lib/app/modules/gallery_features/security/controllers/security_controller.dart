import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class SecurityController extends BaseController {
  final RxBool screenCaptureBlocked = false.obs;
  final RxBool appLockEnabled = false.obs;
  final RxBool jailbreakDetected = false.obs;

  // Read-only: reflects whether the binary is compiled in release mode.
  final bool obfuscationActive = kReleaseMode;

  void toggleScreenCapture(bool v) {
    screenCaptureBlocked.value = v;
    AppSnackbar.info(
      'Demo only — wire up FLAG_SECURE/keychain on real apps',
    );
  }

  void toggleAppLock(bool v) {
    appLockEnabled.value = v;
    AppSnackbar.info(
      'Demo only — wire up FLAG_SECURE/keychain on real apps',
    );
  }

  void runJailbreakCheck() {
    // In production use flutter_jailbreak_detection; here we just cycle state.
    jailbreakDetected.value = !jailbreakDetected.value;
    AppSnackbar.info(
      jailbreakDetected.value
          ? 'Demo: jailbreak/root flag toggled ON'
          : 'Demo: jailbreak/root flag toggled OFF',
    );
  }
}
