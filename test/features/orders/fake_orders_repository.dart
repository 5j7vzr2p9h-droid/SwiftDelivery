import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:white_label_delivery/core/entities/paginated_list_entity.dart';
import 'package:white_label_delivery/core/enums/order_status.dart';
import 'package:white_label_delivery/core/enums/orders_filter.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/features/orders/domain/entities/delivery_address_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/delivery_result_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/not_delivered_reason_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/order_details_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/order_entity.dart';
import 'package:white_label_delivery/features/orders/domain/entities/orders_statistics_entity.dart';
import 'package:white_label_delivery/features/orders/domain/repositories/orders_repository.dart';

OrderEntity fakeOrder(int id) => OrderEntity(
  id: id,
  number: "${3500 + id}",
  status: OrderStatus.onTheWay,
  customerName: "Customer $id",
  customerPhone: "0100123456$id",
  address: DeliveryAddressEntity(description: "Address $id", latitude: null, longitude: null),
  total: 315.0,
  amountDue: 315.0,
  deliveryFee: 15.0,
  canDeliver: true,
  stateHint: null,
  note: null
);

/// Records the requests, and answers each [getOrders] with what [onGetOrders] returns.
final class FakeOrdersRepository implements OrdersRepository{
  final List<({OrdersFilter filter, String searchQuery, int pageIndex})> requests = [];
  FutureOr<Either<Failure, PaginatedListEntity<OrderEntity>>> Function(OrdersFilter filter, String searchQuery, int pageIndex) onGetOrders;

  FakeOrdersRepository(this.onGetOrders);

  @override
  Future<Either<Failure, PaginatedListEntity<OrderEntity>>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  }) async{
    requests.add((filter: filter, searchQuery: searchQuery, pageIndex: pageIndex));
    return onGetOrders(filter, searchQuery, pageIndex);
  }

  @override
  Future<Either<Failure, OrdersStatisticsEntity>> getOrdersStatistics() => throw UnimplementedError();

  @override
  Future<Either<Failure, OrderDetailsEntity>> getOrderDetails(int id) => throw UnimplementedError();

  @override
  Future<Either<Failure, OrderEntity>> markAsPickedUp(int id) => throw UnimplementedError();

  @override
  Future<Either<Failure, OrderEntity>> markAsOnTheWay(int id) => throw UnimplementedError();

  @override
  Future<Either<Failure, DeliveryResultEntity>> markAsDelivered({required int id, required String requestId})
  => throw UnimplementedError();

  @override
  Future<Either<Failure, OrderEntity>> markAsNotDelivered({required int id, required int reasonId, required String note})
  => throw UnimplementedError();

  @override
  Future<Either<Failure, List<NotDeliveredReasonEntity>>> getNotDeliveredReasons() => throw UnimplementedError();
}
