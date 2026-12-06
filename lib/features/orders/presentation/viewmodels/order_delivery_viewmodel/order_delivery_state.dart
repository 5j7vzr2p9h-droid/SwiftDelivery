import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/delivery_result_entity.dart';
import '../../../domain/entities/order_entity.dart';

sealed class const OrderDeliveryState(){
  bool get isLoading => this is MarkAsDeliveredLoadingState || this is MarkAsNotDeliveredLoadingState;
}

final class const OrderDeliveryInitialState() extends OrderDeliveryState;

final class const MarkAsDeliveredLoadingState() extends OrderDeliveryState;

final class const MarkAsDeliveredSuccessState(final DeliveryResultEntity result) extends OrderDeliveryState;

final class const MarkAsDeliveredFailureState(final Failure failure) extends OrderDeliveryState;

final class const MarkAsNotDeliveredLoadingState() extends OrderDeliveryState;

/// The [order] as the backend now has it.
final class const MarkAsNotDeliveredSuccessState(final OrderEntity order) extends OrderDeliveryState;

final class const MarkAsNotDeliveredFailureState(final Failure failure) extends OrderDeliveryState;
