import 'package:dartz/dartz.dart';

import '../../../../core/entities/geo_point_entity.dart';
import '../../../../core/entities/paginated_list_entity.dart';
import '../../../../core/enums/orders_filter.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../../../core/services/location_service.dart';
import '../../domain/entities/delivery_result_entity.dart';
import '../../domain/entities/not_delivered_reason_entity.dart';
import '../../domain/entities/order_details_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/orders_statistics_entity.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_datasource.dart';

final class const OrdersRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final OrdersRemoteDatasource _remoteDatasource,
  required final LocationService _locationService
}) implements OrdersRepository{

  /// Where the rider is, sent with each order's change so the dispatch sees where it happened.
  /// The latest known position, the rider isn't kept waiting for a new one.
  GeoPointEntity? get _position => _locationService.lastPosition?.point;

  @override
  Future<Either<Failure, PaginatedListEntity<OrderEntity>>> getOrders({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  }) => _requestGuard<PaginatedListEntity<OrderEntity>>(
    () => _remoteDatasource.getOrders(
      filter: filter,
      searchQuery: searchQuery,
      pageIndex: pageIndex,
      pageSize: pageSize
    )
  );

  @override
  Future<Either<Failure, OrdersStatisticsEntity>> getOrdersStatistics()
  => _requestGuard<OrdersStatisticsEntity>(_remoteDatasource.getOrdersStatistics);

  @override
  Future<Either<Failure, OrderDetailsEntity>> getOrderDetails(int id)
  => _requestGuard<OrderDetailsEntity>(() => _remoteDatasource.getOrderDetails(id));

  @override
  Future<Either<Failure, OrderEntity>> markAsPickedUp(int id)
  => _requestGuard<OrderEntity>(() => _remoteDatasource.markAsPickedUp(id: id, position: _position));

  @override
  Future<Either<Failure, OrderEntity>> markAsOnTheWay(int id)
  => _requestGuard<OrderEntity>(() => _remoteDatasource.markAsOnTheWay(id: id, position: _position));

  @override
  Future<Either<Failure, DeliveryResultEntity>> markAsDelivered({
    required int id,
    required String requestId
  }) => _requestGuard<DeliveryResultEntity>(
    () => _remoteDatasource.markAsDelivered(id: id, requestId: requestId, position: _position)
  );

  @override
  Future<Either<Failure, OrderEntity>> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note
  }) => _requestGuard<OrderEntity>(
    () => _remoteDatasource.markAsNotDelivered(id: id, reasonId: reasonId, note: note, position: _position)
  );

  @override
  Future<Either<Failure, List<NotDeliveredReasonEntity>>> getNotDeliveredReasons()
  => _requestGuard<List<NotDeliveredReasonEntity>>(_remoteDatasource.getNotDeliveredReasons);
}
