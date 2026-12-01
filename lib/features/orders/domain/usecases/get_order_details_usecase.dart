import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/order_details_entity.dart';
import '../repositories/orders_repository.dart';

final class const GetOrderDetailsUsecase(final OrdersRepository _repository) {

  Future<Either<Failure, OrderDetailsEntity>> call(int id) => _repository.getOrderDetails(id);
}
