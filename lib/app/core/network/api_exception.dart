import 'package:dio/dio.dart';

enum ApiErrorType {
  network,
  timeout,
  server,
  unauthorized,
  forbidden,
  notFound,
  validation,
  cancelled,
  unknown,
}

/// A single, UI-friendly error type. Providers/repositories only ever surface
/// [ApiException] — controllers never see a raw [DioException]. Map new error
/// shapes here, in one place.
class ApiException implements Exception {
  final String message;
  final ApiErrorType type;
  final int? statusCode;
  final Object? raw;

  const ApiException({
    required this.message,
    this.type = ApiErrorType.unknown,
    this.statusCode,
    this.raw,
  });

  bool get isUnauthorized => type == ApiErrorType.unauthorized;

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'The connection timed out. Please try again.',
          type: ApiErrorType.timeout,
        );
      case DioExceptionType.cancel:
        return const ApiException(
          message: 'Request cancelled.',
          type: ApiErrorType.cancelled,
        );
      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'No internet connection.',
          type: ApiErrorType.network,
        );
      case DioExceptionType.badCertificate:
        return const ApiException(
          message: 'Bad SSL certificate.',
          type: ApiErrorType.network,
        );
      case DioExceptionType.badResponse:
        return ApiException._fromResponse(e.response);
      case DioExceptionType.unknown:
        return ApiException(
          message: e.message ?? 'Something went wrong.',
          type: ApiErrorType.unknown,
          raw: e.error,
        );
    }
  }

  factory ApiException._fromResponse(Response<dynamic>? response) {
    final code = response?.statusCode ?? 0;
    final serverMsg = _extractMessage(response?.data);

    final type = switch (code) {
      400 || 422 => ApiErrorType.validation,
      401 => ApiErrorType.unauthorized,
      403 => ApiErrorType.forbidden,
      404 => ApiErrorType.notFound,
      >= 500 => ApiErrorType.server,
      _ => ApiErrorType.unknown,
    };

    final fallback = switch (type) {
      ApiErrorType.unauthorized => 'Your session has expired. Please sign in.',
      ApiErrorType.forbidden => 'You do not have access to this resource.',
      ApiErrorType.notFound => 'The requested resource was not found.',
      ApiErrorType.server => 'Server error. Please try again later.',
      _ => 'Request failed (HTTP $code).',
    };

    return ApiException(
      message: serverMsg ?? fallback,
      type: type,
      statusCode: code,
      raw: response?.data,
    );
  }

  /// dummyjson returns errors as `{ "message": "..." }`.
  static String? _extractMessage(Object? data) {
    if (data is Map && data['message'] is String) {
      return data['message'] as String;
    }
    return null;
  }

  @override
  String toString() => 'ApiException($type, code=$statusCode): $message';
}
