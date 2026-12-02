import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/errors/exceptions.dart';
import 'package:white_label_delivery/core/utils/api_error_handler.dart';

ServerException _serverException(dynamic data){
  final RequestOptions options = RequestOptions(path: "login");
  try{
    ApiErrorHandler.handle(DioException.badResponse(
      statusCode: 401,
      requestOptions: options,
      response: Response<dynamic>(requestOptions: options, statusCode: 401, data: data)
    ));
  }on ServerException catch(exception){
    return exception;
  }
}

void main(){
  test("reads the backend's problem details", () {
    // As the live API answers a wrong password.
    final ServerException exception = _serverException(<String, dynamic>{
      "type": "InvalidCrendentials",
      "title": "Driver.Login",
      "status": 401,
      "detail": "اسم المستخدم أو كلمة المرور غير صحيحة."
    });
    expect(exception.message, "اسم المستخدم أو كلمة المرور غير صحيحة.");
    expect(exception.code, "Driver.Login");
  });

  test("reads the first validation error", () {
    final ServerException exception = _serverException(<String, dynamic>{
      "title": "One or more validation errors occurred.",
      "errors": <String, dynamic>{"ReasonId": <String>["The reason is required."]}
    });
    expect(exception.message, "The reason is required.");
  });

  test("tolerates an empty body", () {
    expect(_serverException("").message, isNull);
  });
}
