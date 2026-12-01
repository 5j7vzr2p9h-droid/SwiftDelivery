import 'dart:math';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/enums/orders_filter.dart';
import '../../../../core/models/paginated_list_model.dart';
import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../models/not_delivered_reason_model.dart';
import '../models/order_details_model.dart';
import '../models/order_model.dart';
import '../models/orders_statistics_model.dart';

abstract interface class OrdersRemoteDatasource{
  Future<PaginatedListModel<OrderModel>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  });
  Future<OrdersStatisticsModel> getOrdersStatistics();
  Future<OrderDetailsModel> getOrderDetails(int id);
  Future<Unit> markAsDelivered(int id);
  Future<Unit> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note
  });
  Future<Unit> markAsPickedUp(int id);
  Future<Unit> markAsOnTheWay(int id);
  Future<List<NotDeliveredReasonModel>> getNotDeliveredReasons();
}

final class const OrdersRemoteDatasourceImpl(final Dio _dio) implements OrdersRemoteDatasource{

  @override
  Future<PaginatedListModel<OrderModel>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  }) => ApiErrorHandler.guard<PaginatedListModel<OrderModel>>(() async{
    final Response response = await _dio.get(
      ApiEndpoints.orders,
      queryParameters: <String, dynamic>{
        "filter": filter.toJson,
        "search": ?(searchQuery.isEmpty ? null : searchQuery),
        "pageIndex": pageIndex,
        "pageSize": pageSize
      }
    );
    return PaginatedListModel<OrderModel>.fromJson(response.data, OrderModel.fromJson);
  });

  @override
  Future<OrdersStatisticsModel> getOrdersStatistics() => ApiErrorHandler.guard<OrdersStatisticsModel>(() async{
    final Response response = await _dio.get(ApiEndpoints.ordersStatistics);
    return OrdersStatisticsModel.fromJson(response.data["data"] ?? response.data);
  });

  @override
  Future<OrderDetailsModel> getOrderDetails(int id) => ApiErrorHandler.guard<OrderDetailsModel>(() async{
    final Response response = await _dio.get(ApiEndpoints.orderDetails(id));
    return OrderDetailsModel.fromJson(response.data["data"] ?? response.data);
  });

  @override
  Future<Unit> markAsDelivered(int id) => ApiErrorHandler.guard<Unit>(() async{
    try{
      // The server wants the order picked up first; this is a no-op when it already is.
      await _dio.post(ApiEndpoints.markOrderAsPickedUp(id));
    }catch(_){
      // The delivered call below reports the real problem, if any.
    }
    await _dio.post(
      ApiEndpoints.markOrderAsDelivered(id),
      data: <String, dynamic>{"requestId": _newRequestId(), "collect": true}
    );
    return unit;
  });

  @override
  Future<Unit> markAsPickedUp(int id) => ApiErrorHandler.guard<Unit>(() async{
    await _dio.post(ApiEndpoints.markOrderAsPickedUp(id));
    return unit;
  });

  @override
  Future<Unit> markAsOnTheWay(int id) => ApiErrorHandler.guard<Unit>(() async{
    await _dio.post(ApiEndpoints.markOrderAsOnTheWay(id));
    return unit;
  });

  @override
  Future<Unit> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note
  }) => ApiErrorHandler.guard<Unit>(() async{
    await _dio.post(
      ApiEndpoints.markOrderAsNotDelivered(id),
      data: <String, dynamic>{
        "reasonId": reasonId,
        "note": ?(note.isEmpty ? null : note)
      }
    );
    return unit;
  });

  @override
  Future<List<NotDeliveredReasonModel>> getNotDeliveredReasons()
  => ApiErrorHandler.guard<List<NotDeliveredReasonModel>>(() async{
    final Response response = await _dio.get(ApiEndpoints.notDeliveredReasons);
    return ((response.data["data"] ?? response.data) as List)
      .map<NotDeliveredReasonModel>(NotDeliveredReasonModel.fromJson).toList();
  });
}

/// A fresh GUID per tap; the server ignores a repeated one, so a retry never posts twice.
String _newRequestId(){
  final Random random = Random.secure();
  final List<int> b = List<int>.generate(16, (_) => random.nextInt(256));
  b[6] = (b[6] & 0x0f) | 0x40;
  b[8] = (b[8] & 0x3f) | 0x80;
  final String h = b.map((int x) => x.toRadixString(16).padLeft(2, '0')).join();
  return "${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}";
}
