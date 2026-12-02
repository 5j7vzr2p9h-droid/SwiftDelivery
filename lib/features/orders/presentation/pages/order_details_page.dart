import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/failure_place_holder.dart';
import '../../domain/entities/delivery_result_entity.dart';
import '../../domain/entities/order_details_entity.dart';
import '../../domain/entities/order_entity.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_cubit.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_state.dart';
import '../viewmodels/order_details_viewmodel/order_details_cubit.dart';
import '../viewmodels/order_details_viewmodel/order_details_state.dart';
import '../widgets/customer_card.dart';
import '../widgets/delivered_success_dialog.dart';
import '../widgets/not_delivered_dialog.dart';
import '../widgets/order_delivery_bottom_bar.dart';
import '../widgets/order_items_section.dart';
import '../widgets/order_price_summary.dart';
import '../widgets/order_status_chip.dart';

final class const OrderDetailsPage({super.key}) extends StatelessWidget {

  void _onDeliveryStateChanged(BuildContext context, OrderDeliveryState state) async{
    switch(state){
      case MoveOrderSuccessState(:final OrderEntity order):
        context.read<OrderDetailsCubit>().onOrderUpdated(order);
        SnackBarMessage.showSuccessMessage(context, context.l10n.orderStatusUpdated);
      case MarkAsDeliveredSuccessState(:final DeliveryResultEntity result):
        final OrderDetailsCubit orderDetailsCubit = context.read<OrderDetailsCubit>()
          ..onStatusChanged(.delivered);
        if(orderDetailsCubit.state case OrderDetailsGetSuccessState(:final OrderDetailsEntity order)){
          final bool isBackToOrders = await DeliveredSuccessDialog.show(
            context,
            orderNumber: order.number,
            collectedAmount: result.collectedAmount
          );
          if(isBackToOrders && context.mounted)
            Navigator.pop(context);
        }
      case MoveOrderFailureState(:final Failure failure) || MarkAsDeliveredFailureState(:final Failure failure):
        SnackBarMessage.showErrorMessage(context, failure.mapFailureToMessage(context));
      case MarkAsNotDeliveredSuccessState(:final OrderEntity order):
        context.read<OrderDetailsCubit>().onOrderUpdated(order);
        SnackBarMessage.showSuccessMessage(context, context.l10n.orderStatusUpdated);
      // The not delivered dialog shows its own failures.
      case OrderDeliveryInitialState() || MoveOrderLoadingState() || MarkAsDeliveredLoadingState()
        || MarkAsNotDeliveredLoadingState() || MarkAsNotDeliveredFailureState():
        break;
    }
  }

  @override
  BlocListener<OrderDeliveryCubit, OrderDeliveryState> build(BuildContext context)
  => BlocListener<OrderDeliveryCubit, OrderDeliveryState>(
    listener: _onDeliveryStateChanged,
    child: BlocBuilder<OrderDetailsCubit, OrderDetailsState>(
      builder: (BuildContext context, OrderDetailsState state)
      => Scaffold(
        appBar: AppBar(
          toolbarHeight: 64.0,
          title: Column(
            mainAxisSize: .min,
            children: <Widget>[
              Text(context.l10n.orderDetails),
              if(state case OrderDetailsGetSuccessState(:final OrderDetailsEntity order))
                Text(
                  "#${order.number}",
                  style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
                )
            ]
          )
        ),
        body: switch(state){
          OrderDetailsInitialState() || OrderDetailsLoadingState() => const Center(
            child: CircularProgressIndicator()
          ),
          OrderDetailsGetFailureState(:final Failure failure) => Center(
            child: FailurePlaceHolder(
              failure: failure,
              onRetry: context.read<OrderDetailsCubit>().init
            )
          ),
          OrderDetailsGetSuccessState(:final OrderDetailsEntity order) => ListView(
            padding: const EdgeInsets.all(pageContentPadding),
            children: <Widget>[
              if(order.status case final OrderStatus status) ...<Widget>[
                Center(child: OrderStatusChip(status)),
                const SizedBox(height: pageContentPadding)
              ],
              CustomerCard(order),
              const SizedBox(height: pageContentPadding),
              OrderItemsSection(order.items),
              const SizedBox(height: defaultItemsSeparator),
              OrderPriceSummary(order)
            ]
          )
        },
        bottomNavigationBar: switch(state){
          OrderDetailsGetSuccessState(:final OrderDetailsEntity order)
            when OrderDeliveryBottomBar.isShownFor(order) => OrderDeliveryBottomBar(
              order,
              onMarkAsNotDelivered: () => NotDeliveredDialog.show(context)
            ),
          _ => null
        }
      )
    )
  );
}
