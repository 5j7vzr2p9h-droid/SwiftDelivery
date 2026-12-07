import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/numerical_values.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/widgets/empty_data_placeholder.dart';
import '../../../../core/widgets/inline_failure.dart';
import '../../../orders/domain/entities/order_entity.dart';
import '../../../orders/presentation/widgets/order_card.dart';
import '../viewmodels/current_orders_viewmodel/current_orders_cubit.dart';
import '../viewmodels/current_orders_viewmodel/current_orders_state.dart';

/// The first few orders still with the rider.
final class const CurrentOrdersList({
  super.key,
  required final ValueChanged<int> _onOrderTap
}) extends StatelessWidget {

  @override
  BlocBuilder<CurrentOrdersCubit, CurrentOrdersState> build(BuildContext context)
  => BlocBuilder<CurrentOrdersCubit, CurrentOrdersState>(
    builder: (BuildContext context, CurrentOrdersState state)
    => switch(state){
      CurrentOrdersInitialState() || CurrentOrdersLoadingState() => const Padding(
        padding: EdgeInsets.symmetric(vertical: 32.0),
        child: Center(child: CircularProgressIndicator())
      ),
      CurrentOrdersGetFailureState(:final Failure failure) => InlineFailure(
        failure: failure,
        onRetry: context.read<CurrentOrdersCubit>().init
      ),
      CurrentOrdersGetSuccessState(:final List<OrderEntity> orders) when orders.isEmpty => Padding(
        padding: const EdgeInsets.symmetric(vertical: 24.0),
        child: EmptyDataPlaceholder(
          iconData: AppIcons.box,
          title: context.l10n.noOrders,
          description: context.l10n.noActiveOrdersDescription
        )
      ),
      CurrentOrdersGetSuccessState(:final List<OrderEntity> orders) => Column(
        spacing: defaultItemsSeparator,
        children: <Widget>[
          for(final OrderEntity order in orders)
            OrderCard(order: order, onTap: () => _onOrderTap(order.id))
        ]
      )
    }
  );
}
