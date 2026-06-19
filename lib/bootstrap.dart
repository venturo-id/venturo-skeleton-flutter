import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:venturo_skeleton/app/app.dart';
import 'package:venturo_skeleton/app/core/config/app_config.dart';
import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/app/core/platform/app_platform.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';
import 'package:venturo_skeleton/app/shared/services/analytics_service.dart';
import 'package:venturo_skeleton/app/shared/services/connectivity_service.dart';
import 'package:venturo_skeleton/app/shared/services/crash_reporting_service.dart';
import 'package:venturo_skeleton/app/shared/services/haptic_service.dart';
import 'package:venturo_skeleton/app/shared/services/locale_service.dart';
import 'package:venturo_skeleton/app/shared/services/permission_service.dart';
import 'package:venturo_skeleton/app/shared/services/storage_service.dart';
import 'package:venturo_skeleton/app/shared/services/secure_storage_service.dart';
import 'package:venturo_skeleton/app/shared/services/theme_preset_service.dart';
import 'package:venturo_skeleton/app/shared/services/typography_service.dart';
import 'package:venturo_skeleton/app/shared/services/update_service.dart';
import 'package:venturo_skeleton/firebase_options.dart';
import 'package:venturo_skeleton/firebase_options_dev.dart';
import 'package:venturo_skeleton/firebase_options_staging.dart';

/// Shared startup for every flavor. The thin `lib/main_<flavor>.dart` entry
/// points just call `bootstrap(Flavor.x)`. This:
///  1. initialises storage (regular + secure) before the first frame,
///  2. initialises Firebase (only if the flavor enables it AND it's configured),
///  3. routes uncaught Flutter/Dart errors to Crashlytics,
///  4. runs the app inside a guarded zone.
Future<void> bootstrap(Flavor flavor) async {
  await runZonedGuarded<Future<void>>(
    () async {
      final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
      // Hold the native splash up until the first frame is scheduled in
      // `VenturoApp` — prevents a white flash between native and Dart UI.
      FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

      FlavorConfig.init(flavor);
      AppConfig.init(flavor);

      await GetStorage.init();
      final box = GetStorage();

      // Services that MUST be ready before runApp (theme, platform, tokens).
      final storage = Get.put(StorageService(box), permanent: true);
      final secureStorage = Get.put(SecureStorageService(), permanent: true);
      await secureStorage.init();
      AppPlatform.override = storage.platformOverride;

      // User-tunable theme, typography, locale — read in VenturoApp via Obx.
      Get.put(ThemePresetService(box), permanent: true);
      Get.put(TypographyService(box), permanent: true);
      Get.put(LocaleService(box), permanent: true);

      // Connectivity, permissions, haptics — app-wide, permanent.
      final connectivity = Get.put(ConnectivityService(), permanent: true);
      await connectivity.init();
      Get.put(PermissionService(), permanent: true);
      Get.put(HapticService(), permanent: true);

      // Firebase: attempt init only when the flavor wants it. If options are still
      // placeholders (or init fails), we degrade gracefully — services stay no-op.
      var firebaseReady = false;
      if (FlavorConfig.instance.enableFirebase) {
        try {
          final options = switch (FlavorConfig.instance.flavor) {
            Flavor.dev => DefaultFirebaseOptionsDev.currentPlatform,
            Flavor.staging => DefaultFirebaseOptionsStaging.currentPlatform,
            Flavor.prod => DefaultFirebaseOptions.currentPlatform,
          };
          await Firebase.initializeApp(options: options);
          firebaseReady = true;
        } catch (e, s) {
          AppLogger.w('Firebase init skipped: $e');
          AppLogger.e('Firebase init error', error: e, stackTrace: s);
        }
      }

      final crashReporting = Get.put(
        CrashReportingService(enabled: firebaseReady),
        permanent: true,
      );
      Get.put(
        AnalyticsService(
          enabled: firebaseReady && FlavorConfig.instance.enableAnalytics,
        ),
        permanent: true,
      );

      if (firebaseReady) {
        // Forward framework + platform errors to Crashlytics.
        FlutterError.onError = crashReporting.recordFlutterError;
        PlatformDispatcher.instance.onError = (error, stack) {
          crashReporting.recordError(error, stack, fatal: true);
          return true;
        };
      }

      // OTA update checker — no-ops in debug / non-Shorebird builds.
      Get.put(UpdateService(), permanent: true);

      runApp(const VenturoApp());
    },
    (error, stack) {
      // Uncaught errors from the guarded zone.
      if (Get.isRegistered<CrashReportingService>()) {
        Get.find<CrashReportingService>().recordError(
          error,
          stack,
          fatal: true,
        );
      } else {
        AppLogger.e('Uncaught zone error', error: error, stackTrace: stack);
      }
    },
  );
}
