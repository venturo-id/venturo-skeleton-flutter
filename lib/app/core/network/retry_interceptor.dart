import 'dart:math';

import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Automatically retries safe (idempotent) requests on transient failures.
///
/// Only GET/HEAD/OPTIONS are retried — retrying POST/PUT/PATCH/DELETE is
/// dangerous because the server may have already applied the mutation.
///
/// Exponential back-off with jitter prevents thundering-herd when many
/// clients hit a temporarily degraded upstream simultaneously.
///
/// The [dioGetter] closure avoids a circular construction dependency: the
/// Dio instance must be fully built before it can be passed in, but the
/// interceptor must be added during Dio construction. A closure defers the
/// actual [Dio] reference lookup to request time.
class RetryInterceptor extends Interceptor {
  final Dio Function() dioGetter;
  final int maxRetries;
  final Duration baseDelay;
  final List<int> retryStatusCodes;
  final _rng = Random();

  static const _kAttemptKey = '__retry_attempt';
  static const _safeMethods = {'GET', 'HEAD', 'OPTIONS'};

  RetryInterceptor({
    required this.dioGetter,
    this.maxRetries = 3,
    this.baseDelay = const Duration(milliseconds: 400),
    this.retryStatusCodes = const [502, 503, 504],
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final options = err.requestOptions;

    if (!_shouldRetry(err, options)) {
      handler.next(err);
      return;
    }

    final attempt = (options.extra[_kAttemptKey] as int? ?? 0) + 1;
    if (attempt > maxRetries) {
      handler.next(err);
      return;
    }

    final delay = _computeDelay(attempt);
    AppLogger.d(
      'Attempt $attempt/$maxRetries for ${options.method} ${options.uri} '
      '— retrying in ${delay.inMilliseconds}ms',
      tag: 'RETRY',
    );

    await Future<void>.delayed(delay);

    // Stamp the counter before re-fetching so the next pass through this
    // interceptor knows how many attempts have already been made.
    options.extra[_kAttemptKey] = attempt;

    try {
      // Re-issue through the parent Dio so the full interceptor chain
      // (AuthInterceptor, logging, etc.) runs again on the retry.
      final response = await dioGetter().fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  bool _shouldRetry(DioException err, RequestOptions options) {
    if (!_safeMethods.contains(options.method.toUpperCase())) return false;

    final isTransientType = err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.sendTimeout ||
        err.type == DioExceptionType.receiveTimeout ||
        err.type == DioExceptionType.connectionError;

    final isRetryableStatus =
        err.response != null &&
        retryStatusCodes.contains(err.response!.statusCode);

    return isTransientType || isRetryableStatus;
  }

  Duration _computeDelay(int attempt) {
    // 2^(attempt-1) growth: 400ms, 800ms, 1600ms … plus random jitter in [0, baseDelay].
    final exponential = baseDelay * pow(2, attempt - 1).toInt();
    final jitter = Duration(
      milliseconds: _rng.nextInt(baseDelay.inMilliseconds + 1),
    );
    return exponential + jitter;
  }
}
