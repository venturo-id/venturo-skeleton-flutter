import 'package:venturo_skeleton/app/core/network/api_exception.dart';

/// A sealed success/failure wrapper returned by every repository method.
/// Controllers `switch` over it — no try/catch needed above the repository.
sealed class ApiResult<T> {
  const ApiResult();

  const factory ApiResult.success(T data) = ApiSuccess<T>;
  const factory ApiResult.failure(ApiException error) = ApiFailure<T>;
}

class ApiSuccess<T> extends ApiResult<T> {
  final T data;
  const ApiSuccess(this.data);
}

class ApiFailure<T> extends ApiResult<T> {
  final ApiException error;
  const ApiFailure(this.error);
}

extension ApiResultX<T> on ApiResult<T> {
  bool get isSuccess => this is ApiSuccess<T>;
  bool get isFailure => this is ApiFailure<T>;

  T? get dataOrNull => switch (this) {
    ApiSuccess<T>(:final data) => data,
    ApiFailure<T>() => null,
  };

  ApiException? get errorOrNull => switch (this) {
    ApiSuccess<T>() => null,
    ApiFailure<T>(:final error) => error,
  };

  /// Collapse both branches into a single value.
  R fold<R>(
    R Function(T data) onSuccess,
    R Function(ApiException error) onFailure,
  ) => switch (this) {
    ApiSuccess<T>(:final data) => onSuccess(data),
    ApiFailure<T>(:final error) => onFailure(error),
  };

  /// Map the success value while preserving a failure.
  ApiResult<R> map<R>(R Function(T data) transform) => switch (this) {
    ApiSuccess<T>(:final data) => ApiSuccess<R>(transform(data)),
    ApiFailure<T>(:final error) => ApiFailure<R>(error),
  };
}
