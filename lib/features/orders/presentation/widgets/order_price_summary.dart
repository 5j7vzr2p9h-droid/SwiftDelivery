import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/enums/order_status.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/order_details_entity.dart';

/// What the order costs, and what the rider collects from the customer.
final class const OrderPriceSummary(final OrderDetailsEntity _order, {super.key}) extends StatelessWidget {

  @override
  AppCard build(BuildContext context)
  => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(defaultItemsSeparator),
          child: Column(
            spacing: 8.0,
            children: <Widget>[
              _PriceRow(label: context.l10n.orderValue, amount: _order.subtotal),
              // Most orders have none of them, so they're shown only when there's one.
              if(_order.discount > 0) _PriceRow(label: context.l10n.discount, amount: _order.discount),
              if(_order.tax > 0) _PriceRow(label: context.l10n.tax, amount: _order.tax),
              if(_order.serviceFee > 0) _PriceRow(label: context.l10n.serviceFee, amount: _order.serviceFee),
              _PriceRow(label: context.l10n.deliveryFee, amount: _order.deliveryFee),
              _PriceRow(label: context.l10n.total, amount: _order.total, style: TextStyles.font16Weight700)
            ]
          )
        ),
        ColoredBox(
          color: AppColors.of(context).highlightContainer!,
          child: Padding(
            padding: const EdgeInsets.all(defaultItemsSeparator),
            // Once delivered there's nothing left to collect, so it shows what was.
            child: _order.status == OrderStatus.delivered ? _PriceRow(
              label: context.l10n.amountCollected,
              amount: _order.paidAmount,
              style: TextStyles.font20Weight700.copyWith(color: AppColors.of(context).onHighlightContainer)
            ) : _PriceRow(
              label: context.l10n.amountToCollect,
              amount: _order.amountDue,
              style: TextStyles.font20Weight700.copyWith(color: AppColors.of(context).onHighlightContainer)
            )
          )
        )
      ]
    )
  );
}

final class const _PriceRow({
  required final String _label,
  required final double _amount,
  final TextStyle _style = TextStyles.font16Weight400
}) extends StatelessWidget {

  @override
  Row build(BuildContext context)
  => Row(
    children: <Widget>[
      Expanded(child: Text(_label, style: _style)),
      Text(
        context.l10n.amountWithCurrency(_amount.formatted),
        style: _style.copyWith(fontWeight: .w700)
      )
    ]
  );
}
