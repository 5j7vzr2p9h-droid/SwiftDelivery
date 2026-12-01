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
    await _dio.post(ApiEndpoints.markOrderAsDelivered(id));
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
