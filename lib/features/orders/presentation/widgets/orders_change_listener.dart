import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import '../viewmodels/orders_statistics_viewmodel/orders_statistics_state.dart';

/// Calls [onOrdersChanged] when the rider's orders may have changed.
///
/// The statistics are re-fetched after every change to an order and on every notification,
/// so the parts of the other tabs that depend on the orders follow them without each screen telling them.
final class const OrdersChangeListener({
  super.key,
  required final VoidCallback _onOrdersChanged,
  required final Widget _child
}) extends StatelessWidget {

  @override
  BlocListener<OrdersStatisticsCubit, OrdersStatisticsState> build(BuildContext context)
  => BlocListener<OrdersStatisticsCubit, OrdersStatisticsState>(
    // Not on their first load, which comes along with the tabs' own.
    listenWhen: (OrdersStatisticsState previous, OrdersStatisticsState current)
      => previous is OrdersStatisticsGetSuccessState && current is OrdersStatisticsGetSuccessState,
    listener: (BuildContext _, OrdersStatisticsState _) => _onOrdersChanged(),
    child: _child
  );
}
