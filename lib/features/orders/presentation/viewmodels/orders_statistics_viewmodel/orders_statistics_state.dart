import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/orders_statistics_entity.dart';

sealed class const OrdersStatisticsState();

final class const OrdersStatisticsInitialState() extends OrdersStatisticsState;

final class const OrdersStatisticsLoadingState() extends OrdersStatisticsState;

final class const OrdersStatisticsGetSuccessState(
  final OrdersStatisticsEntity statistics
) extends OrdersStatisticsState;

final class const OrdersStatisticsGetFailureState(
  final Failure failure
) extends OrdersStatisticsState;
