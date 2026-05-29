import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Thin wrapper over dart:developer logging. Use this instead of `print`
/// (which the linter flags). No-ops in release builds.
class AppLogger {
  AppLogger._();

  static void d(String message, {String tag = 'APP'}) {
    if (kDebugMode) developer.log(message, name: tag);
  }

  static void w(String message, {String tag = 'WARN'}) {
    if (kDebugMode) developer.log(message, name: tag, level: 900);
  }

  static void e(
    String message, {
    String tag = 'ERROR',
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (kDebugMode) {
      developer.log(
        message,
        name: tag,
        level: 1000,
        error: error,
        stackTrace: stackTrace,
      );
    }
  }

  static void net(String message) => d(message, tag: 'NET');
}
