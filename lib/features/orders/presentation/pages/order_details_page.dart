import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/entities/push_notification_entity.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/failure_place_holder.dart';
import '../../../notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_cubit.dart';
import '../../../notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_state.dart';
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
      case MarkAsDeliveredSuccessState(:final DeliveryResultEntity result):
        final OrderDetailsCubit orderDetailsCubit = context.read<OrderDetailsCubit>()
          ..onDelivered(result.collectedAmount);
        if(orderDetailsCubit.state case OrderDetailsGetSuccessState(:final OrderDetailsEntity order)){
          final bool isBackToOrders = await DeliveredSuccessDialog.show(
            context,
            orderNumber: order.number,
            collectedAmount: result.collectedAmount
          );
          if(isBackToOrders && context.mounted)
            Navigator.pop(context);
        }
      case MarkAsDeliveredFailureState(:final Failure failure):
        SnackBarMessage.showErrorMessage(context, failure.mapFailureToMessage(context));
      case MarkAsNotDeliveredSuccessState(:final OrderEntity order):
        context.read<OrderDetailsCubit>().onOrderUpdated(order);
        SnackBarMessage.showSuccessMessage(context, context.l10n.orderStatusUpdated);
      // The not delivered dialog shows its own failures.
      case OrderDeliveryInitialState() || MarkAsDeliveredLoadingState()
        || MarkAsNotDeliveredLoadingState() || MarkAsNotDeliveredFailureState():
        break;
    }
  }

  /// e.g. the restaurant sent it out for delivery, which lets the rider deliver it.
  void _onPushNotification(BuildContext context, PushNotificationsState state){
    final PushNotificationEntity? notification = switch(state){
      PushNotificationReceivedState(:final PushNotificationEntity notification)
        || PushNotificationOpenedState(:final PushNotificationEntity notification) => notification,
      PushNotificationsInitialState() => null
    };
    final OrderDetailsCubit orderDetailsCubit = context.read<OrderDetailsCubit>();
    if(orderDetailsCubit.state case OrderDetailsGetSuccessState(:final OrderDetailsEntity order)
      when notification != null && order.id == notification.orderId)
      orderDetailsCubit.refresh();
  }

  @override
  MultiBlocListener build(BuildContext context)
  => MultiBlocListener(
    listeners: <BlocListener>[
      BlocListener<OrderDeliveryCubit, OrderDeliveryState>(listener: _onDeliveryStateChanged),
      BlocListener<PushNotificationsCubit, PushNotificationsState>(listener: _onPushNotification)
    ],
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
