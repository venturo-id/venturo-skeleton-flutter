import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/bindings/initial_binding.dart';
import 'package:venturo_skeleton/app/core/config/flavor.dart';
import 'package:venturo_skeleton/app/core/i18n/app_translations.dart';
import 'package:venturo_skeleton/app/core/theme/app_theme.dart';
import 'package:venturo_skeleton/app/shared/services/analytics_service.dart';
import 'package:venturo_skeleton/app/shared/services/locale_service.dart';
import 'package:venturo_skeleton/app/shared/services/storage_service.dart';
import 'package:venturo_skeleton/app/shared/services/theme_preset_service.dart';
import 'package:venturo_skeleton/app/shared/services/typography_service.dart';
import 'package:venturo_skeleton/app/global_widgets/banners/offline_banner.dart';
import 'package:venturo_skeleton/app/routes/app_pages.dart';

/// The root GetMaterialApp. Services it reads (storage, analytics, theme preset,
/// typography, locale) are already registered in `bootstrap()` before this
/// builds. Wraps everything in [Obx] so the user-facing theme/locale demos
/// (color palette, dynamic font, i18n) rebuild the app reactively.
class VenturoApp extends StatelessWidget {
  const VenturoApp({super.key});

  @override
  Widget build(BuildContext context) {
    final storage = Get.find<StorageService>();
    final analyticsObserver = Get.find<AnalyticsService>().observer;
    final preset = Get.find<ThemePresetService>();
    final typography = Get.find<TypographyService>();
    final locale = Get.find<LocaleService>();

    return Obx(() {
      final p = preset.current.value;
      final family = typography.family.value.family;
      final scale = typography.scale.value;
      final activeLocale = locale.current.value.locale;

      return GetMaterialApp(
        title: FlavorConfig.instance.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(
          primary: p.primary,
          secondary: p.secondary,
          fontFamily: family,
          fontScale: scale,
        ),
        darkTheme: AppTheme.dark(
          primary: p.primary,
          secondary: p.secondary,
          fontFamily: family,
          fontScale: scale,
        ),
        themeMode: _parseThemeMode(storage.themeMode),
        translations: AppTranslations(),
        locale: activeLocale,
        fallbackLocale: LocaleService.fallback.locale,
        supportedLocales: LocaleService.supported.map((l) => l.locale).toList(),
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialBinding: InitialBinding(),
        initialRoute: AppPages.initial,
        getPages: AppPages.routes,
        defaultTransition: Transition.cupertino,
        navigatorObservers: [if (analyticsObserver != null) analyticsObserver],
        builder: (context, child) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            FlutterNativeSplash.remove();
          });
          return OfflineBanner(child: child ?? const SizedBox.shrink());
        },
      );
    });
  }

  ThemeMode _parseThemeMode(String raw) => switch (raw) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };
}
