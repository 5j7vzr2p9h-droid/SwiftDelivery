import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/enums/orders_filter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../domain/entities/orders_statistics_entity.dart';
import '../viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import '../viewmodels/orders_statistics_viewmodel/orders_statistics_state.dart';

final class const OrdersFilterBar({
  super.key,
  required final ValueNotifier<OrdersFilter> _filterController,
  required final VoidCallback _onSearchPressed
}) extends StatelessWidget {

  @override
  Row build(BuildContext context)
  => Row(
    children: <Widget>[
      Expanded(
        child: BlocBuilder<OrdersStatisticsCubit, OrdersStatisticsState>(
          builder: (BuildContext context, OrdersStatisticsState state){
            final OrdersStatisticsEntity? statistics = switch(state){
              OrdersStatisticsGetSuccessState(:final OrdersStatisticsEntity statistics) => statistics,
              _ => null
            };
            return ValueListenableBuilder<OrdersFilter>(
              valueListenable: _filterController,
              builder: (BuildContext context, OrdersFilter selectedFilter, Widget? _)
              => SingleChildScrollView(
                scrollDirection: .horizontal,
                child: Row(
                  spacing: 8.0,
                  children: <Widget>[
                    _FilterChip(
                      label: _label(context, context.l10n.allOrders, statistics?.inDeliveryCount),
                      isSelected: selectedFilter == OrdersFilter.active,
                      onTap: () => _filterController.value = OrdersFilter.active
                    ),
                    _FilterChip(
                      label: _label(context, context.l10n.finishedOrders, statistics?.finishedCount),
                      isSelected: selectedFilter == OrdersFilter.finished,
                      onTap: () => _filterController.value = OrdersFilter.finished
                    )
                  ]
                )
              )
            );
          }
        )
      ),
      IconButton(
        tooltip: context.l10n.search,
        onPressed: _onSearchPressed,
        icon: const Icon(Icons.search_rounded, size: 28.0)
      )
    ]
  );

  String _label(BuildContext context, String label, int? count)
  => count == null ? label : context.l10n.filterWithCount(label, count);
}

final class const _FilterChip({
  required final String _label,
  required final bool _isSelected,
  required final VoidCallback _onTap
}) extends StatelessWidget {

  @override
  Material build(BuildContext context)
  => Material(
    color: _isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
    shape: StadiumBorder(
      side: _isSelected ? BorderSide.none : BorderSide(color: Theme.of(context).colorScheme.outline)
    ),
    clipBehavior: .antiAlias,
    child: InkWell(
      onTap: _onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
        child: Text(
          _label,
          style: _isSelected
            ? TextStyles.font14Weight700.copyWith(color: Theme.of(context).colorScheme.onPrimary)
            : TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
        )
      )
    )
  );
}
