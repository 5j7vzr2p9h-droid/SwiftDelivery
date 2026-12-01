import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/order_details_entity.dart';

sealed class const OrderDetailsState();

final class const OrderDetailsInitialState() extends OrderDetailsState;

final class const OrderDetailsLoadingState() extends OrderDetailsState;

final class const OrderDetailsGetSuccessState(
  final OrderDetailsEntity order
) extends OrderDetailsState;

final class const OrderDetailsGetFailureState(
  final Failure failure
) extends OrderDetailsState;
