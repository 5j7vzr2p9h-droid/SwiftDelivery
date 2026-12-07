import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/enums/statement_period.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/date_formatter.dart';
import '../../../../core/extensions/safe_bottom_padding.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../di.dart';
import '../../../notifications/presentation/viewmodels/unread_notifications_count_viewmodel/unread_notifications_count_cubit.dart';
import '../../../orders/presentation/widgets/orders_change_listener.dart';
import '../../../orders/presentation/widgets/rider_header.dart';
import '../../../profile/presentation/viewmodels/profile_viewmodel/profile_cubit.dart';
import '../../../reports/presentation/viewmodels/account_statement_viewmodel/account_statement_cubit.dart';
import '../viewmodels/current_orders_viewmodel/current_orders_cubit.dart';
import '../viewmodels/current_orders_viewmodel/current_orders_state.dart';
import '../widgets/current_orders_list.dart';
import '../widgets/home_section_header.dart';
import '../widgets/today_summary.dart';

/// The rider's day at a glance: what they did today, and the orders still with them.
final class const HomeTab({
  super.key,
  /// Opens the order's details, then refreshes what depends on the orders.
  required final ValueChanged<int> _onOrderTap,
  required final VoidCallback _onViewAllOrders
}) extends StatelessWidget {

  // Provided here, not with the main page's cubits, because the reports tab has its own statement.
  @override
  MultiBlocProvider build(BuildContext context)
  => MultiBlocProvider(
    providers: <BlocProvider>[
      BlocProvider<AccountStatementCubit>(
        create: (BuildContext _) => getIt<AccountStatementCubit>(param1: StatementPeriod.today)..init()
      ),
      BlocProvider<CurrentOrdersCubit>(
        create: (BuildContext _) => getIt<CurrentOrdersCubit>()..init()
      )
    ],
    child: _HomeView(onOrderTap: _onOrderTap, onViewAllOrders: _onViewAllOrders)
  );
}

final class const _HomeView({
  required final ValueChanged<int> _onOrderTap,
  required final VoidCallback _onViewAllOrders
}) extends StatelessWidget {

  void _refreshTodayAndOrders(BuildContext context){
    context.read<AccountStatementCubit>().refresh();
    context.read<CurrentOrdersCubit>().init();
  }

  Future<void> _refresh(BuildContext context) => Future.wait<void>(<Future<void>>[
    context.read<AccountStatementCubit>().refresh(),
    context.read<CurrentOrdersCubit>().init(),
    context.read<ProfileCubit>().init(),
    context.read<UnreadNotificationsCountCubit>().refresh()
  ]);

  @override
  OrdersChangeListener build(BuildContext context)
  => OrdersChangeListener(
    onOrdersChanged: () => _refreshTodayAndOrders(context),
    child: ColoredBox(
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
                  onRefresh: () => _refresh(context),
                  child: ListView(
                    // So it can always be pulled to refresh, even when it doesn't fill the screen.
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(pageContentPadding, 12.0, pageContentPadding, pageContentPadding)
                      .withSafeBottom(context),
                    children: <Widget>[
                      HomeSectionHeader(
                        context.l10n.todaySummary,
                        trailing: Text(
                          DateTime.now().formattedDate(context.l10n.localeName),
                          style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).subtitle)
                        )
                      ),
                      const SizedBox(height: 8.0),
                      const TodaySummary(),
                      const SizedBox(height: 24.0),
                      HomeSectionHeader(
                        context.l10n.currentOrders,
                        trailing: BlocBuilder<CurrentOrdersCubit, CurrentOrdersState>(
                          builder: (BuildContext context, CurrentOrdersState state)
                          => switch(state){
                            CurrentOrdersGetSuccessState(:final int count) when count > 0 => TextButton(
                              onPressed: _onViewAllOrders,
                              child: Text(context.l10n.filterWithCount(context.l10n.viewAll, count))
                            ),
                            _ => const SizedBox.shrink()
                          }
                        )
                      ),
                      const SizedBox(height: 8.0),
                      CurrentOrdersList(onOrderTap: _onOrderTap)
                    ]
                  )
                )
              )
            )
          )
        ]
      )
    )
  );
}
