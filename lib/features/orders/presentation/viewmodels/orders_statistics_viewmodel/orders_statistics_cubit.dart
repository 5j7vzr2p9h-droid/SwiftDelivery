import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/orders_statistics_entity.dart';
import '../../../domain/usecases/get_orders_statistics_usecase.dart';
import 'orders_statistics_state.dart';

final class OrdersStatisticsCubit extends Cubit<OrdersStatisticsState>{
  final GetOrdersStatisticsUsecase _getOrdersStatisticsUsecase;
  /// Increases with every request, so an older response arriving last doesn't overwrite a newer one.
  int _request = 0;

  OrdersStatisticsCubit(this._getOrdersStatisticsUsecase): super(const OrdersStatisticsInitialState());

  /// Loads the statistics, also the refresh, which keeps the shown ones until the new ones arrive.
  Future<void> init() async{
    if(state is! OrdersStatisticsGetSuccessState)
      emit(const OrdersStatisticsLoadingState());

    final int request = ++_request;
    final Either<Failure, OrdersStatisticsEntity> result = await _getOrdersStatisticsUsecase();

    if(isClosed || request != _request)
      return;

    result.fold<void>(
      (Failure failure){
        if(state is! OrdersStatisticsGetSuccessState)
          emit(OrdersStatisticsGetFailureState(failure));
      },
      (OrdersStatisticsEntity statistics) => emit(OrdersStatisticsGetSuccessState(statistics))
    );
  }
}
