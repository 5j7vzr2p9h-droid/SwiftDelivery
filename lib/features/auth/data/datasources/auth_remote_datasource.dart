import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';

abstract interface class AuthRemoteDatasource{
  /// Returns the rider's access token, already attached to the next requests.
  Future<String> login({
    required String username,
    required String password
  });
  /// Best effort, the session is ended locally whatever the server answers.
  Future<Unit> logout();
}

final class const AuthRemoteDatasourceImpl(final Dio _dio) implements AuthRemoteDatasource{

  @override
  Future<String> login({
    required String username,
    required String password
  }) => ApiErrorHandler.guard<String>(() async{
    final Response response = await _dio.post(
      ApiEndpoints.login,
      data: <String, String>{
        "username": username,
        "password": password
      }
    );
    final String accessToken = response.data["accessToken"];
    _dio.options.headers["Authorization"] = "Bearer $accessToken";
    return accessToken;
  });

  @override
  Future<Unit> logout() async{
    try{
      await _dio.post(ApiEndpoints.logout);
    }catch(_){
      // The session is ended anyway.
    }
    _dio.options.headers.remove("Authorization");
    return unit;
  }
}
