import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/network/api_exception.dart';
import 'package:venturo_skeleton/app/core/network/api_result.dart';
import 'package:venturo_skeleton/app/core/utils/logger.dart';

/// Base for every repository. [guard] runs a request and converts ANY thrown
/// error into a typed [ApiFailure], so repository methods read as straight-line
/// code and controllers only ever deal with [ApiResult].
abstract class BaseRepository {
  Future<ApiResult<T>> guard<T>(Future<T> Function() request) async {
    try {
      return ApiResult.success(await request());
    } on ApiException catch (e) {
      return ApiResult.failure(e);
    } on DioException catch (e) {
      return ApiResult.failure(ApiException.fromDio(e));
    } catch (e, st) {
      AppLogger.e('Unhandled repository error', error: e, stackTrace: st);
      return ApiResult.failure(
        ApiException(
          message: 'Something went wrong. Please try again.',
          raw: e,
        ),
      );
    }
  }
}
