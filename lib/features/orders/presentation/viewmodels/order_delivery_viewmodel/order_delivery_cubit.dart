import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/usecases/mark_order_as_delivered_usecase.dart';
import '../../../domain/usecases/mark_order_as_not_delivered_usecase.dart';
import 'order_delivery_state.dart';

/// Ends an order's delivery, whether it was delivered or not.
final class OrderDeliveryCubit extends Cubit<OrderDeliveryState>{
  final MarkOrderAsDeliveredUsecase _markOrderAsDeliveredUsecase;
  final MarkOrderAsNotDeliveredUsecase _markOrderAsNotDeliveredUsecase;
  final int _orderId;

  OrderDeliveryCubit({
    required this._markOrderAsDeliveredUsecase,
    required this._markOrderAsNotDeliveredUsecase,
    required this._orderId
  }): super(const OrderDeliveryInitialState());

  Future<void> markAsDelivered() async{
    // A double tap mustn't send it twice.
    if(state.isLoading)
      return;

    emit(const MarkAsDeliveredLoadingState());
    final Either<Failure, Unit> result = await _markOrderAsDeliveredUsecase(_orderId);

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(MarkAsDeliveredFailureState(failure)),
      (Unit _) => emit(const MarkAsDeliveredSuccessState())
    );
  }

  Future<void> markAsNotDelivered({
    required int reasonId,
    required String note
  }) async{
    if(state.isLoading)
      return;

    emit(const MarkAsNotDeliveredLoadingState());
    final Either<Failure, Unit> result = await _markOrderAsNotDeliveredUsecase(
      orderId: _orderId,
      reasonId: reasonId,
      note: note
    );

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(MarkAsNotDeliveredFailureState(failure)),
      (Unit _) => emit(const MarkAsNotDeliveredSuccessState())
    );
  }
}
