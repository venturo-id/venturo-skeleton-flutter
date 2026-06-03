import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/config/app_config.dart';
import 'package:venturo_skeleton/app/core/network/api_interceptors.dart';
import 'package:venturo_skeleton/app/core/network/retry_interceptor.dart';

/// Owns the single configured [Dio] instance. Registered as a permanent
/// service in InitialBinding; providers depend on this, never on raw Dio.
class DioClient {
  late final Dio dio;

  DioClient({
    required AppConfig config,
    required String? Function() tokenProvider,
    required void Function() onUnauthorized,
    required Future<bool> Function() refreshToken,
  }) {
    dio = Dio(
      BaseOptions(
        baseUrl: config.baseUrl,
        connectTimeout: config.connectTimeout,
        receiveTimeout: config.receiveTimeout,
        contentType: Headers.jsonContentType,
        responseType: ResponseType.json,
        // Let our error mapper decide; don't auto-throw on any 4xx/5xx here.
        validateStatus: (status) => status != null && status < 400,
      ),
    );

    // Interceptor order matters:
    // 1. AuthInterceptor   — stamps the token on every outgoing request.
    // 2. RetryInterceptor  — retries transient failures on safe verbs before
    //                        the 401 handler ever sees the error.
    // 3. UnauthorizedInterceptor — refreshes the token on 401, then retries.
    // 4. LoggingInterceptor — logs after all the above so retries are visible.
    dio.interceptors.addAll([
      AuthInterceptor(tokenProvider),
      RetryInterceptor(dioGetter: () => dio),
      UnauthorizedInterceptor(
        refreshToken: refreshToken,
        onUnauthorized: onUnauthorized,
        tokenProvider: tokenProvider,
        dioGetter: () => dio,
      ),
      if (config.enableNetworkLogs) LoggingInterceptor(),
    ]);
  }
}
