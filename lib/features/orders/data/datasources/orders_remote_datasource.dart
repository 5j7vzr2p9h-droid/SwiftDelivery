import 'package:dio/dio.dart';

import '../../../../core/entities/geo_point_entity.dart';
import '../../../../core/enums/orders_filter.dart';
import '../../../../core/models/paginated_list_model.dart';
import '../../../../core/utils/api_endpoints.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../models/delivery_result_model.dart';
import '../models/not_delivered_reason_model.dart';
import '../models/order_details_model.dart';
import '../models/order_model.dart';
import '../models/orders_statistics_model.dart';

/// The [position] sent with an order's change is where the rider was, null when it's not known.
abstract interface class OrdersRemoteDatasource{
  Future<PaginatedListModel<OrderModel>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  });
  Future<OrdersStatisticsModel> getOrdersStatistics();
  Future<OrderDetailsModel> getOrderDetails(int id);
  Future<OrderModel> markAsPickedUp({required int id, required GeoPointEntity? position});
  Future<OrderModel> markAsOnTheWay({required int id, required GeoPointEntity? position});
  /// Sending the same [requestId] again (e.g. retrying after the connection dropped) doesn't deliver it twice.
  Future<DeliveryResultModel> markAsDelivered({
    required int id,
    required String requestId,
    required GeoPointEntity? position
  });
  Future<OrderModel> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note,
    required GeoPointEntity? position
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
    return OrdersStatisticsModel.fromJson(response.data);
  });

  @override
  Future<OrderDetailsModel> getOrderDetails(int id) => ApiErrorHandler.guard<OrderDetailsModel>(() async{
    final Response response = await _dio.get(ApiEndpoints.orderDetails(id));
    return OrderDetailsModel.fromJson(response.data);
  });

  @override
  Future<OrderModel> markAsPickedUp({required int id, required GeoPointEntity? position})
  => ApiErrorHandler.guard<OrderModel>(() async{
    final Response response = await _dio.post(ApiEndpoints.markOrderAsPickedUp(id), data: _position(position));
    return OrderModel.fromJson(response.data);
  });

  @override
  Future<OrderModel> markAsOnTheWay({required int id, required GeoPointEntity? position})
  => ApiErrorHandler.guard<OrderModel>(() async{
    final Response response = await _dio.post(ApiEndpoints.markOrderAsOnTheWay(id), data: _position(position));
    return OrderModel.fromJson(response.data);
  });

  @override
  Future<DeliveryResultModel> markAsDelivered({
    required int id,
    required String requestId,
    required GeoPointEntity? position
  }) => ApiErrorHandler.guard<DeliveryResultModel>(() async{
    final Response response = await _dio.post(
      ApiEndpoints.markOrderAsDelivered(id),
      data: <String, dynamic>{
        "requestId": requestId,
        // The rider takes the cash on delivery, the backend records it as collected.
        "collect": true,
        ..._position(position)
      }
    );
    return DeliveryResultModel.fromJson(response.data);
  });

  @override
  Future<OrderModel> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note,
    required GeoPointEntity? position
  }) => ApiErrorHandler.guard<OrderModel>(() async{
    final Response response = await _dio.post(
      ApiEndpoints.markOrderAsNotDelivered(id),
      data: <String, dynamic>{
        "reasonId": reasonId,
        "note": ?(note.isEmpty ? null : note),
        ..._position(position)
      }
    );
    return OrderModel.fromJson(response.data);
  });

  @override
  Future<List<NotDeliveredReasonModel>> getNotDeliveredReasons()
  => ApiErrorHandler.guard<List<NotDeliveredReasonModel>>(() async{
    final Response response = await _dio.get(ApiEndpoints.notDeliveredReasons);
    return (response.data as List).map<NotDeliveredReasonModel>(NotDeliveredReasonModel.fromJson).toList();
  });

  Map<String, double> _position(GeoPointEntity? position)
  => <String, double>{
    if(position != null) ...<String, double>{
      "latitude": position.latitude,
      "longitude": position.longitude
    }
  };
}
