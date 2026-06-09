import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:local_auth/local_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/core/constants/storage_keys.dart';
import 'package:venturo_skeleton/app/global_widgets/feedback/app_snackbar.dart';

class SocialAuthController extends BaseController {
  final RxnString currentUser = RxnString();
  final RxnString lastProvider = RxnString();
  final RxBool biometricSupported = false.obs;
  final RxBool biometricEnabled = false.obs;

  final _box = GetStorage();
  final _localAuth = LocalAuthentication();

  @override
  void onInit() {
    super.onInit();
    biometricEnabled.value =
        _box.read<bool>(StorageKeys.biometricEnabled) ?? false;
    _checkBiometricSupport();
  }

  Future<void> _checkBiometricSupport() async {
    try {
      final canCheck = await _localAuth.canCheckBiometrics;
      final isSupported = await _localAuth.isDeviceSupported();
      biometricSupported.value = canCheck && isSupported;
    } catch (_) {
      biometricSupported.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      final account = await GoogleSignIn().signIn();
      if (account == null) return;
      currentUser.value = account.email;
      lastProvider.value = 'google';
      AppSnackbar.success('Signed in as ${account.email}');
    } catch (e) {
      AppSnackbar.error('Google sign-in failed: $e');
    }
  }

  Future<void> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final name =
          '${credential.givenName ?? ''} ${credential.familyName ?? ''}'.trim();
      currentUser.value = credential.email ?? (name.isNotEmpty ? name : 'Apple User');
      lastProvider.value = 'apple';
      AppSnackbar.success('Signed in with Apple');
    } catch (e) {
      AppSnackbar.error('Apple sign-in failed: $e');
    }
  }

  Future<void> authenticateBiometric() async {
    if (!biometricSupported.value) {
      AppSnackbar.error('Biometrics not available on this device');
      return;
    }
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Unlock to continue',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      if (authenticated) {
        lastProvider.value = 'biometric';
        AppSnackbar.success('Biometric authentication successful');
      }
    } catch (e) {
      AppSnackbar.error('Biometric authentication failed: $e');
    }
  }

  void toggleBiometric(bool v) {
    biometricEnabled.value = v;
    _box.write(StorageKeys.biometricEnabled, v);
  }

  void signOut() {
    currentUser.value = null;
    lastProvider.value = null;
  }
}
