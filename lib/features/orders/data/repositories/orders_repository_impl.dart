import 'package:dartz/dartz.dart';

import '../../../../core/entities/paginated_list_entity.dart';
import '../../../../core/enums/orders_filter.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../domain/entities/not_delivered_reason_entity.dart';
import '../../domain/entities/order_details_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../../domain/entities/orders_statistics_entity.dart';
import '../../domain/repositories/orders_repository.dart';
import '../datasources/orders_remote_datasource.dart';

final class const OrdersRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final OrdersRemoteDatasource _remoteDatasource
}) implements OrdersRepository{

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
  Future<Either<Failure, Unit>> markAsDelivered(int id)
  => _requestGuard<Unit>(() => _remoteDatasource.markAsDelivered(id));

  @override
  Future<Either<Failure, Unit>> markAsNotDelivered({
    required int id,
    required int reasonId,
    required String note
  }) => _requestGuard<Unit>(
    () => _remoteDatasource.markAsNotDelivered(id: id, reasonId: reasonId, note: note)
  );

  @override
  Future<Either<Failure, List<NotDeliveredReasonEntity>>> getNotDeliveredReasons()
  => _requestGuard<List<NotDeliveredReasonEntity>>(_remoteDatasource.getNotDeliveredReasons);
}
