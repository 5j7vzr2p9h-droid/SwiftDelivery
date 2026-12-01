import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/not_delivered_reason_entity.dart';
import '../repositories/orders_repository.dart';

final class const GetNotDeliveredReasonsUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, List<NotDeliveredReasonEntity>>> call() => _repository.getNotDeliveredReasons();
}
