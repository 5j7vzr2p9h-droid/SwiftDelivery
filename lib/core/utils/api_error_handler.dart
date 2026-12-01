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
        throw ServerException(
          data is Map ? data["message"]?.toString() : null,
          code: data is Map ? data["code"]?.toString() : null
        );
      case .connectionError || .connectionTimeout || .sendTimeout
        || .receiveTimeout || .transformTimeout:
        throw const OfflineException();
      default:
        throw const UnknownException();
    }
  }
}
