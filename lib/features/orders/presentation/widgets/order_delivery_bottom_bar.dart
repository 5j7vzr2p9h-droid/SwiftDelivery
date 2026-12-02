import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../domain/entities/order_entity.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_cubit.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_state.dart';

/// Moves the order along while it's with the rider: picked up, on the way, then delivered or not.
/// Once it ended, shows how.
final class const OrderDeliveryBottomBar(
  final OrderEntity _order,
  {
    super.key,
    required final VoidCallback _onMarkAsNotDelivered
  }
) extends StatelessWidget {

  /// Whether there's anything to show for the [order].
  static bool isShownFor(OrderEntity order)
  => (order.status?.isActive ?? false) || order.status == .delivered || order.status == .notDelivered;

  @override
  DecoratedBox build(BuildContext context)
  => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outline))
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(pageContentPadding),
        child: BlocBuilder<OrderDeliveryCubit, OrderDeliveryState>(
          builder: (BuildContext context, OrderDeliveryState state){
            final OrderStatus status = _order.status!;
            final OrderDeliveryCubit cubit = context.read<OrderDeliveryCubit>();
            return Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              spacing: defaultItemsSeparator,
              children: <Widget>[
                // e.g. the restaurant is still preparing it.
                if(status.isActive && !_order.canDeliver && _order.stateHint != null)
                  Text(
                    _order.stateHint!,
                    textAlign: .center,
                    style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
                  ),
                ?switch(status){
                  .assigned => _MoveButton(
                    label: context.l10n.markAsPickedUp,
                    icon: Icons.inventory_2_outlined,
                    isLoading: state is MoveOrderLoadingState,
                    onPressed: state.isLoading ? null : cubit.markAsPickedUp
                  ),
                  .pickedUp => _MoveButton(
                    label: context.l10n.markAsOnTheWay,
                    icon: Icons.local_shipping_outlined,
                    isLoading: state is MoveOrderLoadingState,
                    onPressed: state.isLoading ? null : cubit.markAsOnTheWay
                  ),
                  .onTheWay || .delivered => _DeliveredButton(
                    isDelivered: status == .delivered,
                    isLoading: state is MarkAsDeliveredLoadingState,
                    // The backend refuses it until the restaurant sends the order out for delivery.
                    onPressed: state.isLoading || !_order.canDeliver ? null : cubit.markAsDelivered
                  ),
                  .notDelivered || .cancelled => null
                },
                if(status != .delivered)
                  _NotDeliveredButton(
                    onPressed: status == .notDelivered || state.isLoading ? null : _onMarkAsNotDelivered
                  )
              ]
            );
          }
        )
      )
    )
  );
}

/// Moves the order to its next step before it's delivered.
final class const _MoveButton({
  required final String _label,
  required final IconData _icon,
  required final bool _isLoading,
  required final VoidCallback? _onPressed
}) extends StatelessWidget {

  @override
  ElevatedButton build(BuildContext context)
  => ElevatedButton.icon(
    onPressed: _onPressed,
    icon: _isLoading
      ? const SizedBox.square(
        dimension: 22.0,
        child: CircularProgressIndicator(strokeWidth: 2.5)
      )
      : Icon(_icon, size: 24.0),
    label: Text(_label)
  );
}

final class const _DeliveredButton({
  required final bool _isDelivered,
  required final bool _isLoading,
  required final VoidCallback? _onPressed
}) extends StatelessWidget {

  @override
  ElevatedButton build(BuildContext context){
    final Color success = AppColors.of(context).success!;
    return ElevatedButton.icon(
      // Once delivered, it stays as a green confirmation that can't be pressed again.
      onPressed: _isDelivered ? null : _onPressed,
      style: _isDelivered
        ? ElevatedButton.styleFrom(
          disabledBackgroundColor: success,
          disabledForegroundColor: Colors.white,
          disabledIconColor: Colors.white
        )
        : null,
      icon: _isLoading
        ? const SizedBox.square(
          dimension: 22.0,
          child: CircularProgressIndicator(strokeWidth: 2.5)
        )
        : const Icon(Icons.check_rounded, size: 26.0),
      label: Text(context.l10n.delivered)
    );
  }
}

final class const _NotDeliveredButton({
  required final VoidCallback? _onPressed
}) extends StatelessWidget {

  @override
  OutlinedButton build(BuildContext context){
    final Color error = Theme.of(context).colorScheme.error;
    return OutlinedButton.icon(
      onPressed: _onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: error,
        iconColor: error,
        // Also once not delivered, as the order's final status.
        disabledForegroundColor: error,
        disabledIconColor: error,
        side: BorderSide(color: error, width: 1.5)
      ),
      icon: const Icon(Icons.close_rounded, size: 26.0),
      label: Text(context.l10n.notDelivered)
    );
  }
}
