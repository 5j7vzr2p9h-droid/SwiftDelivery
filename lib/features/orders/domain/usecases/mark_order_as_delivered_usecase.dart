import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/orders_repository.dart';

final class const MarkOrderAsDeliveredUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, Unit>> call(int orderId) => _repository.markAsDelivered(orderId);
}
