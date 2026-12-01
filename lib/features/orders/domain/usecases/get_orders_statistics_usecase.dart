import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/orders_statistics_entity.dart';
import '../repositories/orders_repository.dart';

final class const GetOrdersStatisticsUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, OrdersStatisticsEntity>> call() => _repository.getOrdersStatistics();
}
