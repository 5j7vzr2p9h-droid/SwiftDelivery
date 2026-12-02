import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';
import '../repositories/orders_repository.dart';

/// The rider set off to the customer.
final class const MarkOrderAsOnTheWayUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, OrderEntity>> call(int orderId) => _repository.markAsOnTheWay(orderId);
}
