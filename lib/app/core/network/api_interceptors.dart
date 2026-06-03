import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Injects `Authorization: Bearer <token>` when a token is available.
/// The token is read lazily via [tokenProvider] so the interceptor doesn't
/// depend on the data layer (wired up in InitialBinding).
class AuthInterceptor extends Interceptor {
  final String? Function() tokenProvider;
  AuthInterceptor(this.tokenProvider);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = tokenProvider();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }
}

/// Handles 401 responses by attempting a token refresh before giving up.
///
/// Uses [QueuedInterceptor] so that multiple concurrent 401s don't each
/// trigger an independent refresh race — they queue and the first one
/// performs the refresh while the rest wait and then retry with the new token.
///
/// The [dioGetter] closure avoids circular construction: the Dio instance
/// must exist before the interceptor can re-issue requests, but interceptors
/// are registered during Dio construction.
class UnauthorizedInterceptor extends QueuedInterceptor {
  final Future<bool> Function() refreshToken;
  final void Function() onUnauthorized;
  final String? Function() tokenProvider;
  final Dio Function() dioGetter;

  static const _kRefreshedKey = '__refreshed';

  UnauthorizedInterceptor({
    required this.refreshToken,
    required this.onUnauthorized,
    required this.tokenProvider,
    required this.dioGetter,
  });

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // A 401 on a request that already carried a refreshed token means the
    // refresh itself produced an invalid token — bail out immediately.
    if (err.requestOptions.extra[_kRefreshedKey] == true) {
      AppLogger.w('Token refresh produced an invalid token — logging out.', tag: 'AUTH');
      onUnauthorized();
      handler.next(err);
      return;
    }

    AppLogger.d('401 received — attempting token refresh.', tag: 'AUTH');
    final refreshed = await refreshToken();

    if (!refreshed) {
      AppLogger.w('Token refresh failed — logging out.', tag: 'AUTH');
      onUnauthorized();
      handler.next(err);
      return;
    }

    AppLogger.d('Token refreshed — retrying original request.', tag: 'AUTH');

    final options = err.requestOptions;
    options.extra[_kRefreshedKey] = true;

    // Re-attach the freshly saved token from the in-memory cache.
    final newToken = tokenProvider();
    if (newToken != null && newToken.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $newToken';
    }

    try {
      final response = await dioGetter().fetch<dynamic>(options);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

/// Compact request/response/error logging (debug builds only).
class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    AppLogger.net('→ ${options.method} ${options.uri}');
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    AppLogger.net(
      '← ${response.statusCode} ${response.requestOptions.method} '
      '${response.requestOptions.uri}',
    );
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    AppLogger.net(
      '✗ ${err.response?.statusCode ?? '-'} '
      '${err.requestOptions.method} ${err.requestOptions.uri} :: ${err.message}',
    );
    handler.next(err);
  }
}
