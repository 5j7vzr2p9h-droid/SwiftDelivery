import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/order_entity.dart';
import 'call_button.dart';
import 'order_status_chip.dart';

final class const OrderCard({
  super.key,
  required final OrderEntity _order,
  required final VoidCallback _onTap
}) extends StatelessWidget {

  @override
  AppCard build(BuildContext context){
    final Color subtitleColor = AppColors.of(context).subtitle!;
    return AppCard(
      onTap: _onTap,
      child: Row(
        spacing: 8.0,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              spacing: 4.0,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text("#${_order.number}", style: TextStyles.font14Weight700)
                    ),
                    if(_order.status case final OrderStatus status) OrderStatusChip(status)
                  ]
                ),
                Row(
                  spacing: 8.0,
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: .start,
                        spacing: 2.0,
                        children: <Widget>[
                          Text(
                            _order.customerName,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: TextStyles.font16Weight700
                          ),
                          Text(
                            _order.address,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: TextStyles.font12Weight400.copyWith(color: subtitleColor)
                          )
                        ]
                      )
                    ),
                    CallButton(_order.customerPhone)
                  ]
                ),
                Row(
                  children: <Widget>[
                    _IconLabel(
                      icon: Icons.inventory_2_outlined,
                      iconColor: subtitleColor,
                      label: context.l10n.amountWithCurrency(_order.total.formatted)
                    ),
                    const Spacer(),
                    if(_order.distanceInKm case final double distance)
                      _IconLabel(
                        icon: Icons.location_on_rounded,
                        iconColor: Theme.of(context).colorScheme.primary,
                        label: context.l10n.distanceInKm(distance.formatted)
                      )
                  ]
                )
              ]
            )
          ),
          Icon(Icons.chevron_right_rounded, color: subtitleColor)
        ]
      )
    );
  }
}

final class const _IconLabel({
  required final IconData _icon,
  required final Color _iconColor,
  required final String _label
}) extends StatelessWidget {

  @override
  Row build(BuildContext context)
  => Row(
    mainAxisSize: .min,
    spacing: 4.0,
    children: <Widget>[
      Icon(_icon, size: 16.0, color: _iconColor),
      Text(_label, style: TextStyles.font14Weight700)
    ]
  );
}
