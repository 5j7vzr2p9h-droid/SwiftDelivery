import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform;

import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../models/notifications_page_model.dart';
import '../models/notifications_read_result_model.dart';

abstract interface class NotificationsRemoteDatasource{
  /// Tells the backend to send the logged in rider's notifications to this device's Firebase Installation ID.
  Future<Unit> registerDevice(String fid);
  Future<NotificationsPageModel> getNotifications({
    required int pageIndex,
    required int pageSize
  });
  /// Marks the rider's notifications with these [ids] as read.
  Future<NotificationsReadResultModel> markAsRead(List<int> ids);
  Future<NotificationsReadResultModel> markAllAsRead();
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

  @override
  Future<NotificationsPageModel> getNotifications({
    required int pageIndex,
    required int pageSize
  }) => ApiErrorHandler.guard<NotificationsPageModel>(() async{
    final Response response = await _dio.get(
      ApiEndpoints.notifications,
      queryParameters: <String, int>{
        "pageIndex": pageIndex,
        "pageSize": pageSize
      }
    );
    return NotificationsPageModel.fromJson(response.data);
  });

  @override
  Future<NotificationsReadResultModel> markAsRead(List<int> ids)
  => ApiErrorHandler.guard<NotificationsReadResultModel>(() async{
    final Response response = await _dio.post(
      ApiEndpoints.readNotifications,
      data: <String, List<int>>{"ids": ids}
    );
    return NotificationsReadResultModel.fromJson(response.data);
  });

  @override
  Future<NotificationsReadResultModel> markAllAsRead()
  => ApiErrorHandler.guard<NotificationsReadResultModel>(() async{
    final Response response = await _dio.post(ApiEndpoints.readAllNotifications);
    return NotificationsReadResultModel.fromJson(response.data);
  });
}
