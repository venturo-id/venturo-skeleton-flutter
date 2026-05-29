import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/config/app_config.dart';
import 'package:venturo_skeleton/app/core/network/api_interceptors.dart';

/// Owns the single configured [Dio] instance. Registered as a permanent
/// service in InitialBinding; providers depend on this, never on raw Dio.
class DioClient {
  late final Dio dio;

  DioClient({
    required AppConfig config,
    required String? Function() tokenProvider,
    required void Function() onUnauthorized,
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

    dio.interceptors.addAll([
      AuthInterceptor(tokenProvider),
      UnauthorizedInterceptor(onUnauthorized),
      if (config.enableNetworkLogs) LoggingInterceptor(),
    ]);
  }
}
