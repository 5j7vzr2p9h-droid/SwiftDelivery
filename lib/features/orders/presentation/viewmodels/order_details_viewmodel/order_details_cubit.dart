import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/enums/order_status.dart';
import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/order_details_entity.dart';
import '../../../domain/entities/order_entity.dart';
import '../../../domain/usecases/get_order_details_usecase.dart';
import 'order_details_state.dart';

final class OrderDetailsCubit extends Cubit<OrderDetailsState>{
  final GetOrderDetailsUsecase _getOrderDetailsUsecase;
  final int _orderId;

  OrderDetailsCubit(this._getOrderDetailsUsecase, {required this._orderId})
    : super(const OrderDetailsInitialState());

  /// Loads the order, also the retry after a failure.
  Future<void> init() async{
    emit(const OrderDetailsLoadingState());
    final Either<Failure, OrderDetailsEntity> result = await _getOrderDetailsUsecase(_orderId);

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(OrderDetailsGetFailureState(failure)),
      (OrderDetailsEntity order) => emit(OrderDetailsGetSuccessState(order))
    );
  }

  /// Re-fetches the order, keeping the shown one meanwhile and when it fails, e.g. when a notification says it changed.
  Future<void> refresh() async{
    if(state is! OrderDetailsGetSuccessState)
      return init();

    final Either<Failure, OrderDetailsEntity> result = await _getOrderDetailsUsecase(_orderId);

    if(isClosed) return;

    result.fold<void>(
      (Failure _){},
      (OrderDetailsEntity order) => emit(OrderDetailsGetSuccessState(order))
    );
  }

  /// Shows the order as just delivered, with the [collectedAmount] taken off what's due, without re-fetching it.
  void onDelivered(double collectedAmount){
    if(state case OrderDetailsGetSuccessState(:final OrderDetailsEntity order))
      emit(OrderDetailsGetSuccessState(order.copyWith(
        status: OrderStatus.delivered,
        amountDue: (order.amountDue - collectedAmount).clamp(0.0, order.amountDue)
      )));
  }

  /// Shows the [order] as the backend answered after it was moved along, without re-fetching it.
  void onOrderUpdated(OrderEntity updatedOrder){
    if(state case OrderDetailsGetSuccessState(:final OrderDetailsEntity order))
      emit(OrderDetailsGetSuccessState(order.withOrder(updatedOrder)));
  }
}
