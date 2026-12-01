import 'package:dartz/dartz.dart';

import '../../../../core/entities/paginated_list_entity.dart';
import '../../../../core/enums/orders_filter.dart';
import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';
import '../repositories/orders_repository.dart';

final class const GetOrdersUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, PaginatedListEntity<OrderEntity>>> call({
    required OrdersFilter filter,
    required String searchQuery,
    required int pageIndex,
    required int pageSize
  }) => _repository.getOrders(
    filter: filter,
    searchQuery: searchQuery.trim(),
    pageIndex: pageIndex,
    pageSize: pageSize
  );
}
