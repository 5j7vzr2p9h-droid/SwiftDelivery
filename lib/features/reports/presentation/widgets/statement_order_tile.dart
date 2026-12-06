import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/date_formatter.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../orders/presentation/widgets/order_status_chip.dart';
import '../../domain/entities/statement_order_entity.dart';

final class const StatementOrderTile(
  final StatementOrderEntity _order,
  {
    super.key,
    /// Null when the order can't be opened.
    final VoidCallback? _onTap
  }
) extends StatelessWidget {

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
                Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  crossAxisAlignment: .center,
                  children: <Widget>[
                    Text("#${_order.number}", style: TextStyles.font14Weight700),
                    if(_order.status case final OrderStatus status) OrderStatusChip(status)
                  ]
                ),
                if(_order.date case final DateTime date)
                  Text(
                    date.formattedDayAndTime(context.l10n.localeName),
                    style: TextStyles.font12Weight400.copyWith(color: subtitleColor)
                  ),
                if(_order.collectedAmount > 0)
                  Text(
                    context.l10n.collectedAmount(context.l10n.amountWithCurrency(_order.collectedAmount.formatted)),
                    style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).success)
                  )
              ]
            )
          ),
          Text(context.l10n.amountWithCurrency(_order.total.formatted), style: TextStyles.font14Weight700),
          if(_onTap != null) Icon(Icons.chevron_right_rounded, color: subtitleColor)
        ]
      )
    );
  }
}
