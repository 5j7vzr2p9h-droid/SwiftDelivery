import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/entities/paginated_list_entity.dart';
import 'package:white_label_delivery/core/enums/orders_filter.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/features/orders/domain/entities/order_entity.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/get_orders_usecase.dart';
import 'package:white_label_delivery/features/orders/presentation/viewmodels/orders_viewmodel/orders_cubit.dart';
import 'package:white_label_delivery/features/orders/presentation/viewmodels/orders_viewmodel/orders_state.dart';

import 'fake_orders_repository.dart';

Either<Failure, PaginatedListEntity<OrderEntity>> _page(List<int> ids, {required int count})
=> Right(PaginatedListEntity<OrderEntity>(
  pageIndex: 0,
  pageSize: 20,
  count: count,
  items: ids.map(fakeOrder).toList()
));

List<int> _shownIds(OrdersCubit cubit)
=> (cubit.state as OrdersGetSuccessState).orders.map((OrderEntity order) => order.id).toList();

void main(){
  test("loads the first page, then appends the next ones until the end", () async{
    final FakeOrdersRepository repository = FakeOrdersRepository(
      (OrdersFilter _, String _, int pageIndex) => switch(pageIndex){
        0 => _page(<int>[1, 2], count: 3),
        // Repeats the 2nd order, as when an order's status changes between two pages.
        _ => _page(<int>[2, 3], count: 3)
      }
    );
    final OrdersCubit cubit = OrdersCubit(GetOrdersUsecase(repository));

    await cubit.init();
    expect(_shownIds(cubit), <int>[1, 2]);
    expect((cubit.state as OrdersGetSuccessState).hasReachedEnd, isFalse);

    await cubit.loadMore();
    expect(_shownIds(cubit), <int>[1, 2, 3]);
    expect((cubit.state as OrdersGetSuccessState).hasReachedEnd, isTrue);

    // Nothing is left to load.
    await cubit.loadMore();
    expect(repository.requests, hasLength(2));
    await cubit.close();
  });

  test("keeps the loaded pages when the next one fails, and retries it only when asked", () async{
    bool isOffline = true;
    final FakeOrdersRepository repository = FakeOrdersRepository(
      (OrdersFilter _, String _, int pageIndex) => pageIndex == 0
        ? _page(<int>[1], count: 2)
        : isOffline ? const Left(OfflineFailure()) : _page(<int>[2], count: 2)
    );
    final OrdersCubit cubit = OrdersCubit(GetOrdersUsecase(repository));

    await cubit.init();
    await cubit.loadMore();
    expect(_shownIds(cubit), <int>[1]);
    expect((cubit.state as OrdersGetSuccessState).loadMoreFailure, isA<OfflineFailure>());

    // Scrolling doesn't spin on the failing request.
    await cubit.loadMore();
    expect(repository.requests, hasLength(2));

    isOffline = false;
    await cubit.loadMore(retry: true);
    expect(_shownIds(cubit), <int>[1, 2]);
    await cubit.close();
  });

  test("reloads from the first page with the new filter and search", () async{
    final FakeOrdersRepository repository = FakeOrdersRepository(
      (OrdersFilter filter, String _, int _) => filter == OrdersFilter.active
        ? _page(<int>[1], count: 1)
        : _page(<int>[9], count: 1)
    );
    final OrdersCubit cubit = OrdersCubit(GetOrdersUsecase(repository));

    await cubit.init();
    await cubit.changeFilter(OrdersFilter.finished);
    expect(_shownIds(cubit), <int>[9]);
    expect((cubit.state as OrdersGetSuccessState).filter, OrdersFilter.finished);

    await cubit.search("  3509 ");
    expect(repository.requests.last, (filter: OrdersFilter.finished, searchQuery: "3509", pageIndex: 0));
    expect((cubit.state as OrdersGetSuccessState).searchQuery, "3509");

    // The same filter or query isn't fetched again.
    await cubit.changeFilter(OrdersFilter.finished);
    await cubit.search("3509");
    expect(repository.requests, hasLength(3));
    await cubit.close();
  });

  test("drops the response of a filter that was changed before it arrived", () async{
    final Completer<Either<Failure, PaginatedListEntity<OrderEntity>>> activeOrders = Completer();
    final FakeOrdersRepository repository = FakeOrdersRepository(
      (OrdersFilter filter, String _, int _) => filter == OrdersFilter.active
        ? activeOrders.future
        : _page(<int>[9], count: 1)
    );
    final OrdersCubit cubit = OrdersCubit(GetOrdersUsecase(repository));

    final Future<void> init = cubit.init();
    await cubit.changeFilter(OrdersFilter.finished);
    activeOrders.complete(_page(<int>[1], count: 1));
    await init;

    expect(_shownIds(cubit), <int>[9]);
    await cubit.close();
  });

  test("keeps the shown orders when refreshing them fails", () async{
    bool isOffline = false;
    final FakeOrdersRepository repository = FakeOrdersRepository(
      (OrdersFilter _, String _, int _) => isOffline ? const Left(OfflineFailure()) : _page(<int>[1], count: 1)
    );
    final OrdersCubit cubit = OrdersCubit(GetOrdersUsecase(repository));

    await cubit.init();
    isOffline = true;
    await cubit.refresh();

    expect(_shownIds(cubit), <int>[1]);
    expect((cubit.state as OrdersGetSuccessState).refreshFailure, isA<OfflineFailure>());
    await cubit.close();
  });
}
