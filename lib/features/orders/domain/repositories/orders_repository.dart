import 'package:dartz/dartz.dart';

import '../../../../core/entities/paginated_list_entity.dart';
import '../../../../core/enums/orders_filter.dart';
import '../../../../core/errors/failures.dart';
import '../entities/delivery_result_entity.dart';
import '../entities/not_delivered_reason_entity.dart';
import '../entities/order_details_entity.dart';
import '../entities/order_entity.dart';
import '../entities/orders_statistics_entity.dart';

/// Moving an order along returns it as the backend now has it, e.g. with its new status.
abstract interface class OrdersRepository {
  /// [searchQuery] matches the order's number or the customer's name, empty for every order.
  /// [pageIndex] starts at 1.
  Future<Either<Failure, PaginatedListEntity<OrderEntity>>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  });
  Future<Either<Failure, OrdersStatisticsEntity>> getOrdersStatistics();
  Future<Either<Failure, OrderDetailsEntity>> getOrderDetails(int id);
  Future<Either<Failure, OrderEntity>> markAsPickedUp(int id);
  Future<Either<Failure, OrderEntity>> markAsOnTheWay(int id);
  /// Retrying with the same [requestId] doesn't deliver it twice.
  Future<Either<Failure, DeliveryResultEntity>> markAsDelivered({
    required int id,
    required String requestId
  });
  /// [note] is empty when the rider didn't write one.
  Future<Either<Failure, OrderEntity>> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note
  });
  Future<Either<Failure, List<NotDeliveredReasonEntity>>> getNotDeliveredReasons();
}
