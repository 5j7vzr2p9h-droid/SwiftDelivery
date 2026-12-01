import '../../../../../core/errors/failures.dart';

sealed class const OrderDeliveryState(){
  bool get isLoading => this is MarkAsDeliveredLoadingState || this is MarkAsNotDeliveredLoadingState;
}

final class const OrderDeliveryInitialState() extends OrderDeliveryState;

final class const MarkAsDeliveredLoadingState() extends OrderDeliveryState;

final class const MarkAsDeliveredSuccessState() extends OrderDeliveryState;

final class const MarkAsDeliveredFailureState(final Failure failure) extends OrderDeliveryState;

final class const MarkAsNotDeliveredLoadingState() extends OrderDeliveryState;

final class const MarkAsNotDeliveredSuccessState() extends OrderDeliveryState;

final class const MarkAsNotDeliveredFailureState(final Failure failure) extends OrderDeliveryState;
