import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Thin wrapper around [FirebaseCrashlytics]. Registered as a permanent
/// [GetxService] in InitialBinding. When [enabled] is false every method is a
/// safe no-op. Crash-reporting failures are swallowed so the reporter can never
/// itself bring down the app. Hook [recordFlutterError]/[recordError] to
/// `FlutterError.onError` and `PlatformDispatcher.instance.onError` in bootstrap.
class CrashReportingService extends GetxService {
  CrashReportingService({required this.enabled});

  /// Wired from the flavor (e.g. `FlavorConfig.instance.enableFirebase`).
  final bool enabled;

  FirebaseCrashlytics get _crashlytics => FirebaseCrashlytics.instance;

  Future<void> recordError(
    Object error,
    StackTrace? stack, {
    bool fatal = false,
    String? reason,
  }) async {
    if (!enabled) return;
    try {
      await _crashlytics.recordError(
        error,
        stack,
        reason: reason,
        fatal: fatal,
      );
    } catch (e, s) {
      AppLogger.e('recordError failed', tag: 'CRASH', error: e, stackTrace: s);
    }
  }

  Future<void> recordFlutterError(FlutterErrorDetails details) async {
    if (!enabled) return;
    try {
      await _crashlytics.recordFlutterError(details);
    } catch (e, s) {
      AppLogger.e(
        'recordFlutterError failed',
        tag: 'CRASH',
        error: e,
        stackTrace: s,
      );
    }
  }

  void log(String message) {
    if (!enabled) return;
    try {
      _crashlytics.log(message);
    } catch (e, s) {
      AppLogger.e('log failed', tag: 'CRASH', error: e, stackTrace: s);
    }
  }

  Future<void> setUserId(String? id) async {
    if (!enabled) return;
    try {
      await _crashlytics.setUserIdentifier(id ?? '');
    } catch (e, s) {
      AppLogger.e('setUserId failed', tag: 'CRASH', error: e, stackTrace: s);
    }
  }

  Future<void> setCustomKey(String key, Object value) async {
    if (!enabled) return;
    try {
      await _crashlytics.setCustomKey(key, value);
    } catch (e, s) {
      AppLogger.e('setCustomKey failed', tag: 'CRASH', error: e, stackTrace: s);
    }
  }

  Future<void> setCollectionEnabled(bool value) async {
    if (!enabled) return;
    try {
      await _crashlytics.setCrashlyticsCollectionEnabled(value);
    } catch (e, s) {
      AppLogger.e(
        'setCollectionEnabled failed',
        tag: 'CRASH',
        error: e,
        stackTrace: s,
      );
    }
  }
}
