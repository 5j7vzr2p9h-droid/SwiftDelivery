import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';
import '../repositories/orders_repository.dart';

/// The rider took the order from the restaurant.
final class const MarkOrderAsPickedUpUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, OrderEntity>> call(int orderId) => _repository.markAsPickedUp(orderId);
}
