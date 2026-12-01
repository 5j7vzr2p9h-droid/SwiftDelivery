import '../../../../../core/enums/orders_filter.dart';
import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/order_entity.dart';

sealed class const OrdersState();

final class const OrdersInitialState() extends OrdersState;

/// Loading the first page.
final class const OrdersLoadingState() extends OrdersState;

final class const OrdersGetSuccessState({
  required final List<OrderEntity> orders,
  /// What [orders] were fetched with.
  required final OrdersFilter filter,
  required final String searchQuery,
  required final bool hasReachedEnd,
  final bool isLoadingMore = false,
  /// Set when loading the next page failed, the loaded pages stay in [orders].
  final Failure? loadMoreFailure,
  /// Set when refreshing the shown orders failed, so they're what's still shown.
  final Failure? refreshFailure
}) extends OrdersState;

/// Failed to load the first page.
final class const OrdersGetFailureState(final Failure failure) extends OrdersState;
