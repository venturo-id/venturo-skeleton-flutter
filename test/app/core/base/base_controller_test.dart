import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:venturo_skeleton/app/core/base/base_controller.dart';
import 'package:venturo_skeleton/app/core/network/api_exception.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/core/state/view_state.dart';

class _Controller extends BaseController {}

const _error = ApiException(message: 'Server down', type: ApiErrorType.server);

Future<ApiResult<List<int>>> _success(List<int> data) async =>
    ApiResult.success(data);

Future<ApiResult<List<int>>> _failure() async =>
    const ApiResult.failure(_error);

void main() {
  group('runGuarded', _runGuardedTests);
  group('runAction', _runActionTests);
}

void _runGuardedTests() {
  late _Controller controller;
  setUp(() => controller = _Controller());

  test('is loading while the task runs, then success', () async {
    final pending = Completer<ApiResult<List<int>>>();
    final run = controller.runGuarded(() => pending.future);

    expect(controller.status.value, ViewStatus.loading);
    pending.complete(const ApiResult.success([1]));
    expect(await run, [1]);
    expect(controller.status.value, ViewStatus.success);
  });

  test('sets empty when isEmpty matches, and still calls onSuccess', () async {
    List<int>? received;
    await controller.runGuarded(
      () => _success([]),
      isEmpty: (data) => data.isEmpty,
      onSuccess: (data) => received = data,
    );

    expect(controller.status.value, ViewStatus.empty);
    expect(received, isEmpty);
  });

  test('sets error with the message and returns null on failure', () async {
    ApiException? received;
    final data = await controller.runGuarded(
      _failure,
      onError: (e) => received = e,
    );

    expect(data, isNull);
    expect(controller.status.value, ViewStatus.error);
    expect(controller.errorMessage.value, 'Server down');
    expect(received, same(_error));
  });

  test('leaves the status alone while loading when showLoading is false', () {
    unawaited(controller.runGuarded(_failure, showLoading: false));

    expect(controller.status.value, ViewStatus.idle);
  });
}

void _runActionTests() {
  late _Controller controller;
  setUp(() => controller = _Controller());

  test('returns true, calls onSuccess, and keeps the page status', () async {
    List<int>? received;
    final ok = await controller.runAction(
      () => _success([7]),
      onSuccess: (data) => received = data,
    );

    expect(ok, isTrue);
    expect(received, [7]);
    expect(controller.status.value, ViewStatus.idle);
    expect(controller.isBusy, isFalse);
  });

  test('returns false and calls onError on failure', () async {
    ApiException? received;
    final ok =
        await controller.runAction(_failure, onError: (e) => received = e);

    expect(ok, isFalse);
    expect(received, same(_error));
    expect(controller.status.value, ViewStatus.idle);
  });

  test('ignores a second call while the first is running', () async {
    final pending = Completer<ApiResult<List<int>>>();
    final first = controller.runAction(() => pending.future);

    expect(controller.isBusy, isTrue);
    expect(await controller.runAction(() => _success([2])), isFalse);
    pending.complete(const ApiResult.success([1]));
    expect(await first, isTrue);
    expect(controller.isBusy, isFalse);
  });
}
