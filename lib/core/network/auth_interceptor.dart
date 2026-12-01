import 'dart:ui' show VoidCallback;

import 'package:dio/dio.dart';

import '../utils/api_endpoints.dart';

/// Ends the session when the server rejects the rider's token.
// The backend's refresh token flow isn't known yet, add it here (like the customers app's) once it is.
final class const AuthInterceptor({
  required final VoidCallback _onSessionExpired
}) extends Interceptor {

  @override
  void onError(DioException err, ErrorInterceptorHandler handler){
    final String path = err.requestOptions.path;
    // A 401 there means wrong credentials, or a session that's already being ended.
    final bool isAuthRequest = path == ApiEndpoints.login || path == ApiEndpoints.logout;

    if(err.response?.statusCode == 401 && !isAuthRequest)
      _onSessionExpired();

    handler.next(err);
  }
}
