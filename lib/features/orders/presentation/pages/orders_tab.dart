import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/routes.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/enums/orders_filter.dart';
import '../../../../core/extensions/safe_bottom_padding.dart';
import '../../../../core/utils/debouncer.dart';
import '../../../notifications/presentation/viewmodels/unread_notifications_count_viewmodel/unread_notifications_count_cubit.dart';
import '../../../profile/presentation/viewmodels/profile_viewmodel/profile_cubit.dart';
import '../../domain/entities/order_entity.dart';
import '../viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import '../viewmodels/orders_viewmodel/orders_cubit.dart';
import '../widgets/orders_filter_bar.dart';
import '../widgets/orders_search_field.dart';
import '../widgets/orders_sliver_list.dart';
import '../widgets/orders_statistics_row.dart';
import '../widgets/rider_header.dart';

final class const OrdersTab({super.key}) extends StatefulWidget {

  @override
  State<OrdersTab> createState() => _OrdersTabState();
}

final class _OrdersTabState extends State<OrdersTab> {
  /// How close to the end of the list the next page starts loading.
  static const double _loadMoreThreshold = 300.0;

  final ValueNotifier<OrdersFilter> _filter = ValueNotifier<OrdersFilter>(OrdersFilter.active);
  final ValueNotifier<bool> _isSearchVisible = ValueNotifier<bool>(false);
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer(delay: const Duration(milliseconds: 500));

  @override
  void initState(){
    super.initState();
    _filter.addListener(_onFilterChanged);
  }

  @override
  void dispose(){
    _filter.removeListener(_onFilterChanged);
    _filter.dispose();
    _isSearchVisible.dispose();
    _searchController.dispose();
    _searchDebouncer.cancel();
    super.dispose();
  }

  void _onFilterChanged() => context.read<OrdersCubit>().changeFilter(_filter.value);

  void _onSearchChanged(String query)
  => _searchDebouncer.run(() => context.read<OrdersCubit>().search(query));

  void _closeSearch(){
    _searchDebouncer.cancel();
    _searchController.clear();
    _isSearchVisible.value = false;
    context.read<OrdersCubit>().search('');
  }

  Future<void> _refresh() => Future.wait<void>(<Future<void>>[
    context.read<OrdersCubit>().refresh(),
    context.read<OrdersStatisticsCubit>().init(),
    context.read<ProfileCubit>().init(),
    context.read<UnreadNotificationsCountCubit>().refresh()
  ]);

  /// The order's status may have changed there, so the orders and the statistics are re-fetched on coming back.
  Future<void> _openOrder(OrderEntity order) async{
    await Navigator.pushNamed<void>(context, Routes.orderDetails, arguments: order.id);
    if(!mounted) return;
    context.read<OrdersCubit>().refresh();
    context.read<OrdersStatisticsCubit>().init();
  }

  bool _onScroll(ScrollNotification notification){
    if(notification.metrics.extentAfter < _loadMoreThreshold)
      context.read<OrdersCubit>().loadMore();
    return false;
  }

  @override
  ColoredBox build(BuildContext context)
  => ColoredBox(
    color: Theme.of(context).colorScheme.primary,
    child: Column(
      children: <Widget>[
        const SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(pageContentPadding, 12.0, pageContentPadding, 28.0),
            child: RiderHeader()
          )
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28.0)),
            child: ColoredBox(
              color: Theme.of(context).scaffoldBackgroundColor,
              child: RefreshIndicator(
                onRefresh: _refresh,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: CustomScrollView(
                    // So it can always be pulled to refresh, even when the orders don't fill it.
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: <Widget>[
                      const SliverPadding(
                        padding: EdgeInsets.fromLTRB(pageContentPadding, 20.0, pageContentPadding, 16.0),
                        sliver: SliverToBoxAdapter(child: OrdersStatisticsRow())
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(horizontal: pageContentPadding),
                        sliver: SliverToBoxAdapter(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _isSearchVisible,
                            builder: (BuildContext context, bool isSearchVisible, Widget? _)
                            => AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: isSearchVisible
                                ? OrdersSearchField(
                                  textController: _searchController,
                                  onChanged: _onSearchChanged,
                                  onClosed: _closeSearch
                                )
                                : OrdersFilterBar(
                                  filterController: _filter,
                                  onSearchPressed: () => _isSearchVisible.value = true
                                )
                            )
                          )
                        )
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.all(pageContentPadding).withSafeBottom(context),
                        sliver: OrdersSliverList(onOrderTap: _openOrder)
                      )
                    ]
                  )
                )
              )
            )
          )
        )
      ]
    )
  );
}
