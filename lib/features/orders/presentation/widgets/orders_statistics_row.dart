import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/text_styles.dart';
import '../../domain/entities/orders_statistics_entity.dart';
import '../viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import '../viewmodels/orders_statistics_viewmodel/orders_statistics_state.dart';

final class const OrdersStatisticsRow({super.key}) extends StatelessWidget {

  @override
  BlocBuilder<OrdersStatisticsCubit, OrdersStatisticsState> build(BuildContext context)
  => BlocBuilder<OrdersStatisticsCubit, OrdersStatisticsState>(
    builder: (BuildContext context, OrdersStatisticsState state){
      // A dash until they're loaded, the cards keep their place meanwhile.
      final OrdersStatisticsEntity? statistics = switch(state){
        OrdersStatisticsGetSuccessState(:final OrdersStatisticsEntity statistics) => statistics,
        _ => null
      };
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: .stretch,
          spacing: defaultItemsSeparator,
          children: <Widget>[
            Expanded(
              child: _StatisticCard(
                icon: Icon(
                  AppIcons.clipboardList,
                  color: Theme.of(context).colorScheme.primary,
                ),
                value: statistics?.totalCount,
                label: context.l10n.totalOrders
              )
            ),
            Expanded(
              child: _StatisticCard(
                icon: Icon(
                  AppIcons.shippingFast,
                  color: Theme.of(context).colorScheme.primary,
                ),
                value: statistics?.inDeliveryCount,
                label: context.l10n.inDelivery
              )
            ),
            Expanded(
              child: _StatisticCard(
                icon: Icon(
                  AppIcons.clipboardCheck,
                  color: AppColors.of(context).success!,
                ),
                value: statistics?.deliveredCount,
                label: context.l10n.delivered
              )
            )
          ]
        )
      );
    }
  );
}

final class const _StatisticCard({
  required final Widget _icon,
  required final int? _value,
  required final String _label
}) extends StatelessWidget {

  @override
  DecoratedBox build(BuildContext context)
  => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.all(Radius.circular(defaultRadius)),
      border: Border.all(color: Theme.of(context).colorScheme.outline)
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      child: Column(
        spacing: 4.0,
        children: <Widget>[
          _icon,
          Text(_value?.toString() ?? "–", style: TextStyles.font22Weight700),
          Text(
            _label,
            maxLines: 1,
            overflow: .ellipsis,
            style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).subtitle)
          )
        ]
      )
    )
  );
}
