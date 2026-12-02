import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/request_id.dart';
import '../../../domain/entities/delivery_result_entity.dart';
import '../../../domain/entities/order_entity.dart';
import '../../../domain/usecases/mark_order_as_delivered_usecase.dart';
import '../../../domain/usecases/mark_order_as_not_delivered_usecase.dart';
import '../../../domain/usecases/mark_order_as_on_the_way_usecase.dart';
import '../../../domain/usecases/mark_order_as_picked_up_usecase.dart';
import 'order_delivery_state.dart';

/// Moves an order along its delivery: picked up, on the way, then delivered or not.
final class OrderDeliveryCubit extends Cubit<OrderDeliveryState>{
  final MarkOrderAsPickedUpUsecase _markOrderAsPickedUpUsecase;
  final MarkOrderAsOnTheWayUsecase _markOrderAsOnTheWayUsecase;
  final MarkOrderAsDeliveredUsecase _markOrderAsDeliveredUsecase;
  final MarkOrderAsNotDeliveredUsecase _markOrderAsNotDeliveredUsecase;
  final int _orderId;
  /// One for every attempt to deliver this order, so a retry after a dropped connection,
  /// whose first attempt may have reached the server, isn't recorded (and collected) twice.
  final String _deliveryRequestId = generateRequestId();

  OrderDeliveryCubit({
    required this._markOrderAsPickedUpUsecase,
    required this._markOrderAsOnTheWayUsecase,
    required this._markOrderAsDeliveredUsecase,
    required this._markOrderAsNotDeliveredUsecase,
    required this._orderId
  }): super(const OrderDeliveryInitialState());

  Future<void> markAsPickedUp() => _move(_markOrderAsPickedUpUsecase.call);

  Future<void> markAsOnTheWay() => _move(_markOrderAsOnTheWayUsecase.call);

  Future<void> _move(Future<Either<Failure, OrderEntity>> Function(int orderId) usecase) async{
    // A double tap mustn't send it twice.
    if(state.isLoading)
      return;

    emit(const MoveOrderLoadingState());
    final Either<Failure, OrderEntity> result = await usecase(_orderId);

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(MoveOrderFailureState(failure)),
      (OrderEntity order) => emit(MoveOrderSuccessState(order))
    );
  }

  Future<void> markAsDelivered() async{
    if(state.isLoading)
      return;

    emit(const MarkAsDeliveredLoadingState());
    final Either<Failure, DeliveryResultEntity> result = await _markOrderAsDeliveredUsecase(
      orderId: _orderId,
      requestId: _deliveryRequestId
    );

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(MarkAsDeliveredFailureState(failure)),
      (DeliveryResultEntity result) => emit(MarkAsDeliveredSuccessState(result))
    );
  }

  Future<void> markAsNotDelivered({
    required int reasonId,
    required String note
  }) async{
    if(state.isLoading)
      return;

    emit(const MarkAsNotDeliveredLoadingState());
    final Either<Failure, OrderEntity> result = await _markOrderAsNotDeliveredUsecase(
      orderId: _orderId,
      reasonId: reasonId,
      note: note
    );

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(MarkAsNotDeliveredFailureState(failure)),
      (OrderEntity order) => emit(MarkAsNotDeliveredSuccessState(order))
    );
  }
}
