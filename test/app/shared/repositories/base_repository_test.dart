import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:venturo_skeleton/app/core/network/api_exception.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/shared/repositories/base_repository.dart';

class _Repository extends BaseRepository {}

final _request = RequestOptions(path: '/products');

final _repository = _Repository();

void main() {
  group('guard passes through', _passThroughTests);
  group('guard maps errors', _errorMappingTests);
}

void _passThroughTests() {
  test('returns the value of a request that completes', () async {
    final result = await _repository.guard(() async => 'ok');

    expect(result.dataOrNull, 'ok');
  });

  test('passes an ApiException through unchanged', () async {
    const error = ApiException(message: 'nope', type: ApiErrorType.forbidden);

    final result = await _repository.guard<String>(() async => throw error);

    expect(result.errorOrNull, same(error));
  });
}

void _errorMappingTests() {
  test('maps a DioException timeout to ApiErrorType.timeout', () async {
    final result = await _repository.guard<String>(
      () async => throw DioException.connectionTimeout(
        timeout: const Duration(seconds: 1),
        requestOptions: _request,
      ),
    );

    expect(result.errorOrNull?.type, ApiErrorType.timeout);
  });

  test('maps a 401 response and keeps the server message', () async {
    final result = await _repository.guard<String>(
      () async => throw DioException.badResponse(
        statusCode: 401,
        requestOptions: _request,
        response: Response(
          requestOptions: _request,
          statusCode: 401,
          data: {'message': 'Token expired'},
        ),
      ),
    );

    final error = result.errorOrNull;
    expect(error?.type, ApiErrorType.unauthorized);
    expect(error?.statusCode, 401);
    expect(error?.message, 'Token expired');
  });

  test('turns any other error into a generic failure', () async {
    final result = await _repository.guard<String>(
      () async => throw StateError('bug'),
    );

    final error = result.errorOrNull;
    expect(error?.type, ApiErrorType.unknown);
    expect(error?.message, 'Something went wrong. Please try again.');
    expect(error?.raw, isA<StateError>());
  });
}
