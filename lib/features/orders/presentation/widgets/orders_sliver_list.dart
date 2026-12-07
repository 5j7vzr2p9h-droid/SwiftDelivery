import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/numerical_values.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/widgets/empty_data_placeholder.dart';
import '../../../../core/widgets/failure_place_holder.dart';
import '../../../../core/widgets/load_more_footer.dart';
import '../../domain/entities/order_entity.dart';
import '../viewmodels/orders_viewmodel/orders_cubit.dart';
import '../viewmodels/orders_viewmodel/orders_state.dart';
import 'order_card.dart';

/// The orders, as a sliver of the orders tab's scroll view.
final class const OrdersSliverList({
  super.key,
  required final ValueChanged<OrderEntity> _onOrderTap
}) extends StatelessWidget {

  @override
  BlocConsumer<OrdersCubit, OrdersState> build(BuildContext context)
  => BlocConsumer<OrdersCubit, OrdersState>(
    listenWhen: (OrdersState previous, OrdersState current)
      => current is OrdersGetSuccessState && current.refreshFailure != null,
    listener: (BuildContext context, OrdersState state){
      if(state case OrdersGetSuccessState(:final Failure refreshFailure))
        SnackBarMessage.showErrorMessage(context, refreshFailure.mapFailureToMessage(context));
    },
    builder: (BuildContext context, OrdersState state)
    => switch(state){
      OrdersInitialState() || OrdersLoadingState() => const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator())
      ),
      OrdersGetFailureState(:final Failure failure) => SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: FailurePlaceHolder(
            failure: failure,
            onRetry: context.read<OrdersCubit>().init
          )
        )
      ),
      OrdersGetSuccessState(:final List<OrderEntity> orders) when orders.isEmpty => SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: EmptyDataPlaceholder(
            iconData: state.searchQuery.isEmpty ? AppIcons.box : Icons.search_off_rounded,
            title: state.searchQuery.isEmpty ? context.l10n.noOrders : context.l10n.noSearchResults,
            description: state.searchQuery.isNotEmpty ? null : switch(state.filter){
              .active => context.l10n.noActiveOrdersDescription,
              .finished => context.l10n.noFinishedOrdersDescription
            }
          )
        )
      ),
      OrdersGetSuccessState(:final List<OrderEntity> orders) => SliverList.separated(
        // The footer, while there's a next page.
        itemCount: orders.length + (state.hasReachedEnd ? 0 : 1),
        separatorBuilder: (BuildContext context, int _) => const SizedBox(height: defaultItemsSeparator),
        itemBuilder: (BuildContext context, int index)
        => index < orders.length
          ? OrderCard(
            order: orders[index],
            onTap: () => _onOrderTap(orders[index])
          )
          : LoadMoreFooter(
            failure: state.loadMoreFailure,
            onRetry: () => context.read<OrdersCubit>().loadMore(retry: true)
          )
      )
    }
  );
}
