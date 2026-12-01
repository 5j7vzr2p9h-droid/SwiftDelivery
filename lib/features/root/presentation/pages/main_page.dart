import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/extensions/context_l10n.dart';
import '../../../orders/presentation/pages/orders_tab.dart';
import '../../../tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_cubit.dart';
import '../../../tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_state.dart';
import '../../../tracking/presentation/widgets/location_tracking_banner.dart';
import '../widgets/app_bottom_navigation_bar.dart';
import '../widgets/coming_soon_tab.dart';

final class const MainPage({super.key}) extends StatefulWidget {

  @override
  State<MainPage> createState() => _MainPageState();
}

final class _MainPageState extends State<MainPage> {
  final ValueNotifier<MainTab> _currentTab = ValueNotifier<MainTab>(MainTab.orders);
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState(){
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose(){
    _lifecycleListener.dispose();
    _currentTab.dispose();
    super.dispose();
  }

  // The rider may be back from the settings where they turned the location on.
  void _onResume(){
    final LocationTrackingCubit trackingCubit = context.read<LocationTrackingCubit>();
    if(trackingCubit.state is LocationTrackingUnavailableState)
      trackingCubit.start();
  }

  @override
  Scaffold build(BuildContext context)
  => Scaffold(
    // Kept alive while switching between them, so each one keeps its filters and scroll.
    body: ValueListenableBuilder<MainTab>(
      valueListenable: _currentTab,
      builder: (BuildContext context, MainTab currentTab, Widget? _)
      => IndexedStack(
        index: currentTab.index,
        children: <Widget>[
          ComingSoonTab(context.l10n.home),
          const OrdersTab(),
          ComingSoonTab(context.l10n.reports),
          ComingSoonTab(context.l10n.account)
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
  );
}
