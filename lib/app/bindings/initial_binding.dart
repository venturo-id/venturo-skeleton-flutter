import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/config/app_config.dart';
import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/app/core/network/certificate_pinning.dart';
import 'package:venturo_skeleton/app/core/network/dio_client.dart';
import 'package:venturo_skeleton/app/data/providers/auth_provider.dart';
import 'package:venturo_skeleton/app/data/providers/product_provider.dart';
import 'package:venturo_skeleton/app/data/repositories/auth_repository.dart';
import 'package:venturo_skeleton/app/data/repositories/product_repository.dart';
import 'package:venturo_skeleton/app/data/services/secure_storage_service.dart';
import 'package:venturo_skeleton/app/data/services/storage_service.dart';
import 'package:venturo_skeleton/app/routes/app_routes.dart';

/// Registers app-wide dependencies before the first route builds. Providers and
/// repositories are lazy + `fenix` so they survive even if every referencing
/// controller is disposed.
///
/// Core services ([StorageService], [SecureStorageService], analytics & crash
/// reporting) are registered earlier in `bootstrap()` because they must be ready
/// before runApp — here we just reuse them via Get.find.
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final config = AppConfig.instance;
    final storage = Get.find<StorageService>();
    final secureStorage = Get.find<SecureStorageService>();

    final dioClient = Get.put<DioClient>(
      DioClient(
        config: config,
        // Sync read from the in-memory token cache (hydrated in bootstrap).
        tokenProvider: () => secureStorage.accessToken,
        onUnauthorized: _handleUnauthorized,
        // Deferred Get.find so AuthRepository is resolved at call-time, not
        // at DioClient construction time (AuthRepository isn't registered yet).
        refreshToken: () => Get.find<AuthRepository>().refreshSession(),
      ),
      permanent: true,
    );
    final dio = dioClient.dio;

    // Optional certificate pinning (no-op while the fingerprint list is empty).
    CertificatePinning.apply(
      dio,
      allowedSha256: FlavorConfig.instance.certificateSha256,
    );

    // Providers (raw data sources).
    Get.lazyPut<AuthProvider>(() => AuthProvider(dio), fenix: true);
    Get.lazyPut<ProductProvider>(() => ProductProvider(dio), fenix: true);

    // Repositories (business-facing data API).
    Get.lazyPut<AuthRepository>(
      () => AuthRepository(
        provider: Get.find<AuthProvider>(),
        storage: storage,
        secureStorage: secureStorage,
        config: config,
      ),
      fenix: true,
    );
    Get.lazyPut<ProductRepository>(
      () => ProductRepository(
        provider: Get.find<ProductProvider>(),
        config: config,
      ),
      fenix: true,
    );
  }

  void _handleUnauthorized() {
    Get.find<SecureStorageService>().clearTokens();
    Get.find<StorageService>().clearUser();
    if (Get.currentRoute != Routes.login) {
      Get.offAllNamed(Routes.login);
    }
  }
}
