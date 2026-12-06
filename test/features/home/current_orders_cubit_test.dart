import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/entities/paginated_list_entity.dart';
import 'package:white_label_delivery/core/enums/orders_filter.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/features/home/presentation/viewmodels/current_orders_viewmodel/current_orders_cubit.dart';
import 'package:white_label_delivery/features/home/presentation/viewmodels/current_orders_viewmodel/current_orders_state.dart';
import 'package:white_label_delivery/features/orders/domain/entities/order_entity.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/get_orders_usecase.dart';

import '../orders/fake_orders_repository.dart';

void main(){
  test("shows the first active orders, with how many there are in all", () async{
    final FakeOrdersRepository repository = FakeOrdersRepository(
      (OrdersFilter _, String _, int _) => Right(PaginatedListEntity<OrderEntity>(
        pageIndex: 1,
        pageSize: 3,
        count: 5,
        items: <int>[1, 2, 3].map(fakeOrder).toList()
      ))
    );
    final CurrentOrdersCubit cubit = CurrentOrdersCubit(GetOrdersUsecase(repository));

    await cubit.init();

    final CurrentOrdersGetSuccessState state = cubit.state as CurrentOrdersGetSuccessState;
    expect(state.orders.map((OrderEntity order) => order.id), <int>[1, 2, 3]);
    expect(state.count, 5);
    expect(repository.requests.single.filter, OrdersFilter.active);
    await cubit.close();
  });

  test("keeps the shown orders when refreshing them fails", () async{
    bool isOffline = false;
    final FakeOrdersRepository repository = FakeOrdersRepository(
      (OrdersFilter _, String _, int _) => isOffline
        ? const Left(OfflineFailure())
        : Right(PaginatedListEntity<OrderEntity>(pageIndex: 1, pageSize: 3, count: 1, items: <OrderEntity>[fakeOrder(1)]))
    );
    final CurrentOrdersCubit cubit = CurrentOrdersCubit(GetOrdersUsecase(repository));

    await cubit.init();
    isOffline = true;
    await cubit.init();

    expect((cubit.state as CurrentOrdersGetSuccessState).orders, hasLength(1));
    await cubit.close();
  });
}
