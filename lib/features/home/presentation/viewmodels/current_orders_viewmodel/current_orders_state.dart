import '../../../../../core/errors/failures.dart';
import '../../../../orders/domain/entities/order_entity.dart';

sealed class const CurrentOrdersState();

final class const CurrentOrdersInitialState() extends CurrentOrdersState;

final class const CurrentOrdersLoadingState() extends CurrentOrdersState;

final class const CurrentOrdersGetSuccessState({
  /// The first few of them.
  required final List<OrderEntity> orders,
  /// All of them, more than [orders] when they don't all fit.
  required final int count
}) extends CurrentOrdersState;

final class const CurrentOrdersGetFailureState(final Failure failure) extends CurrentOrdersState;
