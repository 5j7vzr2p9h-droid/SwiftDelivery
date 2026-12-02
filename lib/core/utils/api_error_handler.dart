import 'package:dio/dio.dart';

import '../errors/exceptions.dart';

abstract final class const ApiErrorHandler() {
  /// Runs a datasource's [request], turning whatever it throws into the app's exceptions.
  static Future<T> guard<T>(Future<T> Function() request) async{
    try{
      return await request();
    }on DioException catch(exception){
      handle(exception);
    }catch(_){
      // e.g. a response that doesn't match its model.
      throw const UnknownException();
    }
  }

  static Never handle(DioException exception){
    switch(exception.type){
      case .badResponse:
        final dynamic data = exception.response?.data;
        throw data is Map
          ? ServerException(_message(data), code: data["title"]?.toString())
          // e.g. the empty body of an expired token's 401.
          : const ServerException(null);
      case .connectionError || .connectionTimeout || .sendTimeout
        || .receiveTimeout || .transformTimeout:
        throw const OfflineException();
      default:
        throw const UnknownException();
    }
  }

  /// The backend answers with ASP.NET's problem details: {"title": "Driver.Login", "detail": "the translated message"},
  /// or for invalid fields {"title": "One or more validation errors occurred.", "errors": {"Field": ["message"]}}.
  static String? _message(Map data){
    if(data["detail"] case final String detail when detail.isNotEmpty)
      return detail;
    if(data["errors"] case final Map errors)
      for(final dynamic messages in errors.values)
        if(messages case [final String message, ...])
          return message;
    return null;
  }
}
