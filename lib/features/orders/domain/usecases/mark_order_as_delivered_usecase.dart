import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/delivery_result_entity.dart';
import '../repositories/orders_repository.dart';

final class const MarkOrderAsDeliveredUsecase(final OrdersRepository _repository) {

  /// Pass the same [requestId] when retrying, so an attempt that reached the server isn't processed twice.
  Future<Either<Failure, DeliveryResultEntity>> call({
    required int orderId,
    required String requestId
  }) => _repository.markAsDelivered(id: orderId, requestId: requestId);
}
