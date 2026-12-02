import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/entities/paginated_list_entity.dart';
import '../../../../../core/enums/orders_filter.dart';
import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/order_entity.dart';
import '../../../domain/usecases/get_orders_usecase.dart';
import 'orders_state.dart';

final class OrdersCubit extends Cubit<OrdersState>{
  // The backend counts its pages from 1.
  static const int _firstPageIndex = 1, _pageSize = 20;

  final GetOrdersUsecase _getOrdersUsecase;

  OrdersFilter _filter = OrdersFilter.active;
  String _searchQuery = '';
  int _nextPageIndex = _firstPageIndex;
  List<OrderEntity> _orders = <OrderEntity>[];
  /// Bumped with every first page request, so the responses of the requests made before it are dropped.
  int _generation = 0;

  OrdersCubit(this._getOrdersUsecase): super(const OrdersInitialState());

  /// Loads the first page, also the retry after a failure.
  Future<void> init() => _loadFirstPage(keepShownOrders: false);

  Future<void> changeFilter(OrdersFilter filter) async{
    if(filter == _filter)
      return;
    _filter = filter;
    await _loadFirstPage(keepShownOrders: false);
  }

  Future<void> search(String query) async{
    if(query.trim() == _searchQuery)
      return;
    _searchQuery = query.trim();
    await _loadFirstPage(keepShownOrders: false);
  }

  /// Re-fetches the first page keeping the shown orders meanwhile, e.g. on pull to refresh,
  /// or after an order's status was changed.
  Future<void> refresh() => _loadFirstPage(keepShownOrders: true);

  /// Loads the next page. Does nothing while a page is loading or after the last one,
  /// and after a failed attempt unless [retry] is set, so scrolling can't spin on a failing request.
  Future<void> loadMore({bool retry = false}) async{
    final OrdersState currentState = state;
    if(currentState is! OrdersGetSuccessState || currentState.hasReachedEnd
      || currentState.isLoadingMore || (currentState.loadMoreFailure != null && !retry))
      return;

    final int generation = _generation;
    emit(_successState(hasReachedEnd: false, isLoadingMore: true));

    final Either<Failure, PaginatedListEntity<OrderEntity>> result = await _fetchPage(_nextPageIndex);

    if(isClosed || generation != _generation)
      return;

    result.fold<void>(
      (Failure failure) => emit(_successState(hasReachedEnd: false, loadMoreFailure: failure)),
      _onPageLoaded
    );
  }

  Future<void> _loadFirstPage({required bool keepShownOrders}) async{
    final int generation = ++_generation;
    final bool isShowingOrders = keepShownOrders && state is OrdersGetSuccessState;
    if(!isShowingOrders)
      emit(const OrdersLoadingState());

    final Either<Failure, PaginatedListEntity<OrderEntity>> result = await _fetchPage(_firstPageIndex);

    if(isClosed || generation != _generation)
      return;

    result.fold<void>(
      (Failure failure){
        if(state case final OrdersGetSuccessState current when isShowingOrders)
          emit(_successState(hasReachedEnd: current.hasReachedEnd, refreshFailure: failure));
        else
          emit(OrdersGetFailureState(failure));
      },
      (PaginatedListEntity<OrderEntity> page){
        _nextPageIndex = _firstPageIndex;
        _orders = <OrderEntity>[];
        _onPageLoaded(page);
      }
    );
  }

  Future<Either<Failure, PaginatedListEntity<OrderEntity>>> _fetchPage(int pageIndex)
  => _getOrdersUsecase(
    filter: _filter,
    searchQuery: _searchQuery,
    pageIndex: pageIndex,
    pageSize: _pageSize
  );

  /// Skips the orders that are already loaded, since an order that changes its status
  /// between two page requests shifts the backend's pages.
  void _onPageLoaded(PaginatedListEntity<OrderEntity> page){
    _nextPageIndex++;
    final Set<int> loadedIds = <int>{
      for(final OrderEntity order in _orders) order.id
    };
    _orders = <OrderEntity>[
      ..._orders,
      ...page.items.where((OrderEntity order) => !loadedIds.contains(order.id))
    ];
    emit(_successState(hasReachedEnd: page.items.isEmpty || _orders.length >= page.count));
  }

  OrdersGetSuccessState _successState({
    required bool hasReachedEnd,
    bool isLoadingMore = false,
    Failure? loadMoreFailure,
    Failure? refreshFailure
  }) => OrdersGetSuccessState(
    orders: _orders,
    filter: _filter,
    searchQuery: _searchQuery,
    hasReachedEnd: hasReachedEnd,
    isLoadingMore: isLoadingMore,
    loadMoreFailure: loadMoreFailure,
    refreshFailure: refreshFailure
  );
}
