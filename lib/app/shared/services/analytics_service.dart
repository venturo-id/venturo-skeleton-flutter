import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Thin wrapper around [FirebaseAnalytics]. Registered as a permanent
/// [GetxService] in InitialBinding. When [enabled] is false every method is a
/// safe no-op, so the rest of the app can call it unconditionally regardless of
/// flavor. Firebase failures are swallowed (analytics must never crash the app).
class AnalyticsService extends GetxService {
  AnalyticsService({required this.enabled});

  /// Wired from the flavor (e.g. `FlavorConfig.instance.enableFirebase`).
  final bool enabled;

  FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

  /// Pass to `GetMaterialApp.navigatorObservers` for automatic screen tracking.
  /// Null when disabled so the app can spread it conditionally.
  FirebaseAnalyticsObserver? get observer =>
      enabled ? FirebaseAnalyticsObserver(analytics: _analytics) : null;

  Future<void> logEvent(String name, {Map<String, Object>? parameters}) async {
    if (!enabled) return;
    try {
      await _analytics.logEvent(name: name, parameters: parameters);
    } catch (e, s) {
      AppLogger.e('logEvent failed', tag: 'ANALYTICS', error: e, stackTrace: s);
    }
  }

  Future<void> logScreenView(String screenName) async {
    if (!enabled) return;
    try {
      await _analytics.logScreenView(screenName: screenName);
    } catch (e, s) {
      AppLogger.e(
        'logScreenView failed',
        tag: 'ANALYTICS',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> setUserId(String? id) async {
    if (!enabled) return;
    try {
      await _analytics.setUserId(id: id);
    } catch (e, s) {
      AppLogger.e(
        'setUserId failed',
        tag: 'ANALYTICS',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> setUserProperty({required String name, String? value}) async {
    if (!enabled) return;
    try {
      await _analytics.setUserProperty(name: name, value: value);
    } catch (e, s) {
      AppLogger.e(
        'setUserProperty failed',
        tag: 'ANALYTICS',
        error: e,
        stackTrace: s,
      );
    }
  }

  Future<void> setCollectionEnabled(bool value) async {
    if (!enabled) return;
    try {
      await _analytics.setAnalyticsCollectionEnabled(value);
    } catch (e, s) {
      AppLogger.e(
        'setCollectionEnabled failed',
        tag: 'ANALYTICS',
        error: e,
        stackTrace: s,
      );
    }
  }
}
