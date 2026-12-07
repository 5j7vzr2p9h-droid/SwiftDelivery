import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/routing/routes.dart';
import '../../../../core/entities/push_notification_entity.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../home/presentation/pages/home_tab.dart';
import '../../../notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_cubit.dart';
import '../../../notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_state.dart';
import '../../../notifications/presentation/viewmodels/unread_notifications_count_viewmodel/unread_notifications_count_cubit.dart';
import '../../../orders/presentation/pages/orders_tab.dart';
import '../../../orders/presentation/viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import '../../../orders/presentation/viewmodels/orders_viewmodel/orders_cubit.dart';
import '../../../profile/presentation/pages/profile_tab.dart';
import '../../../reports/presentation/pages/reports_tab.dart';
import '../../../tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_cubit.dart';
import '../../../tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_state.dart';
import '../../../tracking/presentation/widgets/location_tracking_banner.dart';
import '../widgets/app_bottom_navigation_bar.dart';

final class const MainPage({super.key}) extends StatefulWidget {

  @override
  State<MainPage> createState() => _MainPageState();
}

final class _MainPageState extends State<MainPage> {
  final ValueNotifier<MainTab> _currentTab = ValueNotifier<MainTab>(MainTab.home);
  late final AppLifecycleListener _lifecycleListener;
  late final PushNotificationsCubit _pushNotificationsCubit;

  @override
  void initState(){
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _onResume);
    // Here, so the notifications come while the rider is logged in, and stop with the logout that removes this page.
    _pushNotificationsCubit = context.read<PushNotificationsCubit>()..start();
  }

  @override
  void dispose(){
    _pushNotificationsCubit.stop();
    _lifecycleListener.dispose();
    _currentTab.dispose();
    super.dispose();
  }

  void _onPushNotification(BuildContext context, PushNotificationsState state){
    switch(state){
      case PushNotificationReceivedState(:final PushNotificationEntity notification, :final bool isShownBySystem):
        // e.g. a new order, or the bell's count.
        _refresh();
        if(_text(notification) case final String text when !isShownBySystem)
          SnackBarMessage.showInfoMessage(context, text);
      case PushNotificationOpenedState(:final PushNotificationEntity notification):
        if(notification.orderId case final int orderId){
          _currentTab.value = MainTab.orders;
          _openOrder(orderId);
        }
        else
          _refresh();
      case PushNotificationsInitialState():
        break;
    }
  }

  String? _text(PushNotificationEntity notification){
    final String text = <String?>[notification.title, notification.body].nonNulls.join("\n").trim();
    return text.isEmpty ? null : text;
  }

  void _refresh(){
    context.read<OrdersCubit>().refresh();
    context.read<OrdersStatisticsCubit>().init();
    context.read<UnreadNotificationsCountCubit>().refresh();
  }

  /// From any tab, the orders are re-fetched on coming back, since the rider may have changed it there,
  /// and the home and reports tabs follow the statistics' refresh.
  Future<void> _openOrder(int orderId) async{
    await Navigator.pushNamed<void>(context, Routes.orderDetails, arguments: orderId);
    if(mounted)
      _refresh();
  }

  // The rider may be back from the settings where they turned the location on,
  // and the notifications that arrived in the background aren't reported to the app.
  void _onResume(){
    context.read<UnreadNotificationsCountCubit>().refresh();
    final LocationTrackingCubit trackingCubit = context.read<LocationTrackingCubit>();
    if(trackingCubit.state is LocationTrackingUnavailableState)
      trackingCubit.start();
  }

  @override
  BlocListener<PushNotificationsCubit, PushNotificationsState> build(BuildContext context)
  => BlocListener<PushNotificationsCubit, PushNotificationsState>(
    listener: _onPushNotification,
    child: Scaffold(
      // Kept alive while switching between them, so each one keeps its filters and scroll.
      body: ValueListenableBuilder<MainTab>(
        valueListenable: _currentTab,
        builder: (BuildContext context, MainTab currentTab, Widget? _)
        => IndexedStack(
          index: currentTab.index,
          children: <Widget>[
            HomeTab(
              onOrderTap: _openOrder,
              onViewAllOrders: () => _currentTab.value = MainTab.orders
            ),
            const OrdersTab(),
            ReportsTab(onOrderTap: _openOrder),
            const ProfileTab()
          ]
        )
      ),
      bottomNavigationBar: Column(
        mainAxisSize: .min,
        children: <Widget>[
          const LocationTrackingBanner(),
          AppBottomNavigationBar(_currentTab)
        ]
      )
    )
  );
}
