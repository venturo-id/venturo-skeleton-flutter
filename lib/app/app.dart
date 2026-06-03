import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/bindings/initial_binding.dart';
import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/app/core/theme/app_theme.dart';
import 'package:venturo_skeleton/app/data/services/analytics_service.dart';
import 'package:venturo_skeleton/app/data/services/storage_service.dart';
import 'package:venturo_skeleton/app/global_widgets/banners/offline_banner.dart';
import 'package:venturo_skeleton/app/routes/app_pages.dart';

/// The root GetMaterialApp. Services it reads (storage, analytics) are already
/// registered in `bootstrap()` before this builds.
class VenturoApp extends StatelessWidget {
  const VenturoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<StorageService>();
    final analyticsObserver = Get.find<AnalyticsService>().observer;

    return GetMaterialApp(
      title: FlavorConfig.instance.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _parseThemeMode(storage.themeMode),
      initialBinding: InitialBinding(),
      initialRoute: AppPages.initial,
      getPages: AppPages.routes,
      defaultTransition: Transition.cupertino,
      // Automatic screen-view tracking when Analytics is enabled.
      navigatorObservers: [if (analyticsObserver != null) analyticsObserver],
      // First-frame callback removes the native splash; OfflineBanner sits
      // above every route so the offline strip is global.
      builder: (context, child) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          FlutterNativeSplash.remove();
        });
        return OfflineBanner(child: child ?? const SizedBox.shrink());
      },
    );
  }

  ThemeMode _parseThemeMode(String raw) => switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
