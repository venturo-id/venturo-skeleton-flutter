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

/// Reacts to 401 responses by clearing the session and redirecting to login.
/// The actual side-effect is provided by InitialBinding via [onUnauthorized].
class UnauthorizedInterceptor extends Interceptor {
  final void Function() onUnauthorized;
  bool _handling = false;

  UnauthorizedInterceptor(this.onUnauthorized);

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401 && !_handling) {
      _handling = true;
      onUnauthorized();
      _handling = false;
    }
    handler.next(err);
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
