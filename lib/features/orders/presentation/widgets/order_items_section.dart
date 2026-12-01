import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/order_details_entity.dart';

final class const OrderItemsSection(final List<OrderItemEntity> _items, {super.key}) extends StatelessWidget {

  @override
  Column build(BuildContext context)
  => Column(
    crossAxisAlignment: .stretch,
    spacing: 8.0,
    children: <Widget>[
      Row(
        children: <Widget>[
          Expanded(
            child: Text(context.l10n.orderDetails, style: TextStyles.font16Weight700)
          ),
          DecoratedBox(
            decoration: ShapeDecoration(
              color: AppColors.of(context).highlightContainer,
              shape: const StadiumBorder()
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
              child: Text(
                context.l10n.itemsCount(_items.length),
                style: TextStyles.font12Weight700.copyWith(color: AppColors.of(context).onHighlightContainer)
              )
            )
          )
        ]
      ),
      AppCard(
        padding: const EdgeInsets.symmetric(horizontal: defaultItemsSeparator),
        child: Column(
          children: <Widget>[
            for(final (int index, OrderItemEntity item) in _items.indexed) ...<Widget>[
              if(index > 0) const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  spacing: 8.0,
                  children: <Widget>[
                    Expanded(child: Text(item.name, style: TextStyles.font14Weight700)),
                    Text(
                      "× ${item.quantity}",
                      textDirection: .ltr,
                      style: TextStyles.font14Weight700
                    )
                  ]
                )
              )
            ]
          ]
        )
      )
    ]
  );
}
