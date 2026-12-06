import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';

abstract interface class NotificationsRemoteDatasource{
  /// Tells the backend to send the logged in rider's notifications to this device's Firebase Installation ID.
  Future<Unit> registerDevice(String fid);
}

final class const NotificationsRemoteDatasourceImpl(final Dio _dio) implements NotificationsRemoteDatasource{

  /// The backend takes the FID in `token`, where it took the old FCM tokens, and moves a FID registered
  /// by another rider to the caller, so it's sent on every login.
  @override
  Future<Unit> registerDevice(String fid) => ApiErrorHandler.guard<Unit>(() async{
    await _dio.post(
      ApiEndpoints.device,
      data: <String, String>{
        "token": fid,
        "platform": defaultTargetPlatform == .iOS ? "ios" : "android"
      }
    );
    return unit;
  });
}
