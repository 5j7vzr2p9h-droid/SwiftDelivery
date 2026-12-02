import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/order_entity.dart';
import '../repositories/orders_repository.dart';

final class const MarkOrderAsNotDeliveredUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, OrderEntity>> call({
    required int orderId,
    required int reasonId,
    String note = ''
  }) => _repository.markAsNotDelivered(
    id: orderId,
    reasonId: reasonId,
    note: note.trim()
  );
}
