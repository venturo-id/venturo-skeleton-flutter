import 'package:dio/dio.dart';
import 'package:venturo_skeleton/app/core/constants/api_constants.dart';
import 'package:venturo_skeleton/app/shared/models/user_model.dart';

/// Raw data source for auth endpoints. Providers ONLY make the call and parse —
/// they don't catch errors (the repository does) and don't touch storage.
class AuthProvider {
  final Dio _dio;
  AuthProvider(this._dio);

  /// Returns the raw login payload (includes user fields + tokens).
  Future<Map<String, dynamic>> login({
    required String username,
    required String password,
  }) async {
    final res = await _dio.post(
      ApiConstants.login,
      data: {'username': username, 'password': password},
    );
    return res.data as Map<String, dynamic>;
  }

  Future<UserModel> me() async {
    final res = await _dio.get(ApiConstants.me);
    return UserModel.fromJson(res.data as Map<String, dynamic>);
  }

  /// Exchanges a refresh token for a new access/refresh token pair.
  /// Providers throw; the repository maps the error.
  Future<Map<String, dynamic>> refresh({required String refresh}) async {
    final res = await _dio.post(
      ApiConstants.refresh,
      data: {'refreshToken': refresh},
    );
    return res.data as Map<String, dynamic>;
  }
}
