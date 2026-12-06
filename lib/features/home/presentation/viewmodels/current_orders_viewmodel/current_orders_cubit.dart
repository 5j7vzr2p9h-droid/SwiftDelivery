import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/entities/paginated_list_entity.dart';
import '../../../../../core/enums/orders_filter.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../orders/domain/entities/order_entity.dart';
import '../../../../orders/domain/usecases/get_orders_usecase.dart';
import 'current_orders_state.dart';

/// The first few orders still with the rider, for the home tab. The orders tab lists all of them.
final class CurrentOrdersCubit extends Cubit<CurrentOrdersState>{
  static const int _shownCount = 3;

  final GetOrdersUsecase _getOrdersUsecase;
  /// Increases with every request, so an older response arriving last doesn't overwrite a newer one.
  int _request = 0;

  CurrentOrdersCubit(this._getOrdersUsecase): super(const CurrentOrdersInitialState());

  /// Loads the orders, also the retry after a failure and the refresh, which keeps the shown ones meanwhile.
  Future<void> init() async{
    if(state is! CurrentOrdersGetSuccessState)
      emit(const CurrentOrdersLoadingState());

    final int request = ++_request;
    final Either<Failure, PaginatedListEntity<OrderEntity>> result = await _getOrdersUsecase(
      filter: OrdersFilter.active,
      searchQuery: '',
      // The backend counts its pages from 1.
      pageIndex: 1,
      pageSize: _shownCount
    );

    if(isClosed || request != _request)
      return;

    result.fold<void>(
      (Failure failure){
        if(state is! CurrentOrdersGetSuccessState)
          emit(CurrentOrdersGetFailureState(failure));
      },
      (PaginatedListEntity<OrderEntity> page) => emit(CurrentOrdersGetSuccessState(
        orders: page.items.take(_shownCount).toList(),
        count: page.count
      ))
    );
  }
}
