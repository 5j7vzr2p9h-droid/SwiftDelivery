import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_cubit.dart';
import '../viewmodels/order_delivery_viewmodel/order_delivery_state.dart';

/// Ends the delivery while the order is on its way, then shows how it ended.
final class const OrderDeliveryBottomBar(
  final OrderStatus _status,
  {
    super.key,
    required final VoidCallback _onMarkAsDelivered,
    required final VoidCallback _onMarkAsNotDelivered
  }
) extends StatelessWidget {

  /// Whether there's anything to show for the [status].
  static bool isShownFor(OrderStatus? status)
  => status == .inDelivery || status == .delivered || status == .notDelivered;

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
          builder: (BuildContext context, OrderDeliveryState state)
          => Column(
            mainAxisSize: .min,
            spacing: defaultItemsSeparator,
            children: <Widget>[
              if(_status != .notDelivered)
                _DeliveredButton(
                  isDelivered: _status == .delivered,
                  isLoading: state is MarkAsDeliveredLoadingState,
                  onPressed: state.isLoading ? null : _onMarkAsDelivered
                ),
              if(_status != .delivered)
                _NotDeliveredButton(
                  onPressed: _status == .notDelivered || state.isLoading ? null : _onMarkAsNotDelivered
                )
            ]
          )
        )
      )
    )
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
