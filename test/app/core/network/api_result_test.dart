import 'package:flutter_test/flutter_test.dart';
import 'package:venturo_skeleton/app/core/network/api_exception.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';

const _error = ApiException(message: 'boom', type: ApiErrorType.server);

void main() {
  group('ApiResult.success', _successTests);
  group('ApiResult.failure', _failureTests);
}

void _successTests() {
  const ApiResult<int> result = ApiResult.success(2);

  test('exposes the data and no error', () {
    expect(result.isSuccess, isTrue);
    expect(result.isFailure, isFalse);
    expect(result.dataOrNull, 2);
    expect(result.errorOrNull, isNull);
  });

  test('fold takes the success branch', () {
    expect(result.fold((data) => 'data $data', (e) => 'error'), 'data 2');
  });

  test('map transforms the data', () {
    expect(result.map((data) => data * 10).dataOrNull, 20);
  });
}

void _failureTests() {
  const ApiResult<int> result = ApiResult.failure(_error);

  test('exposes the error and no data', () {
    expect(result.isFailure, isTrue);
    expect(result.dataOrNull, isNull);
    expect(result.errorOrNull, same(_error));
  });

  test('fold takes the failure branch', () {
    expect(result.fold((data) => 'data', (e) => e.message), 'boom');
  });

  test('map keeps the failure and skips the transform', () {
    var called = false;
    final mapped = result.map((data) {
      called = true;
      return data * 10;
    });

    expect(called, isFalse);
    expect(mapped.errorOrNull, same(_error));
  });
}
