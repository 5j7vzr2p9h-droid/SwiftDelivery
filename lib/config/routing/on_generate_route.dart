import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../di.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/viewmodels/login_viewmodel/login_cubit.dart';
import '../../features/directions/presentation/pages/directions_page.dart';
import '../../features/directions/presentation/viewmodels/directions_viewmodel/directions_cubit.dart';
import '../../features/legal/presentation/pages/privacy_policy_page.dart';
import '../../features/notifications/presentation/pages/notifications_page.dart';
import '../../features/notifications/presentation/viewmodels/notifications_viewmodel/notifications_cubit.dart';
import '../../features/notifications/presentation/viewmodels/unread_notifications_count_viewmodel/unread_notifications_count_cubit.dart';
import '../../features/orders/domain/entities/delivery_address_entity.dart';
import '../../features/orders/presentation/pages/order_details_page.dart';
import '../../features/orders/presentation/viewmodels/order_delivery_viewmodel/order_delivery_cubit.dart';
import '../../features/orders/presentation/viewmodels/order_details_viewmodel/order_details_cubit.dart';
import '../../features/orders/presentation/viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import '../../features/orders/presentation/viewmodels/orders_viewmodel/orders_cubit.dart';
import '../../features/profile/presentation/viewmodels/profile_viewmodel/profile_cubit.dart';
import '../../features/root/presentation/pages/main_page.dart';
import '../../features/tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_cubit.dart';
import 'routes.dart';

abstract final class const AppRoutes(){
  static Route<Object?> onGenerateRoute(RouteSettings route){
    switch(route.name){
      case Routes.login:
        return _materialPageRoute<void>(
          BlocProvider<LoginCubit>(
            create: (BuildContext _) => getIt<LoginCubit>(),
            child: const LoginPage()
          )
        );
      case Routes.orderDetails:
        final int orderId = route.arguments as int;
        return _materialPageRoute<void>(
          MultiBlocProvider(
            providers: <BlocProvider>[
              BlocProvider<OrderDetailsCubit>(
                create: (BuildContext _) => getIt<OrderDetailsCubit>(param1: orderId)..init()
              ),
              BlocProvider<OrderDeliveryCubit>(
                create: (BuildContext _) => getIt<OrderDeliveryCubit>(param1: orderId)
              )
            ],
            child: const OrderDetailsPage()
          )
        );
      case Routes.notifications:
        return _materialPageRoute<void>(
          BlocProvider<NotificationsCubit>(
            create: (BuildContext _) => getIt<NotificationsCubit>()..init(),
            child: const NotificationsPage()
          )
        );
      case Routes.privacyPolicy:
        return _materialPageRoute<void>(const PrivacyPolicyPage());
      case Routes.directions:
        final DeliveryAddressEntity destination = route.arguments as DeliveryAddressEntity;
        return _materialPageRoute<void>(
          BlocProvider<DirectionsCubit>(
            create: (BuildContext _) => getIt<DirectionsCubit>(param1: destination),
            child: DirectionsPage(destination)
          )
        );
    }
    return _materialPageRoute<void>(
      // Provided above the tabs, so they're loaded once and kept while switching between them.
      MultiBlocProvider(
        providers: <BlocProvider>[
          // Here, so the rider is followed while logged in, and stops with the logout that removes this route.
          BlocProvider<LocationTrackingCubit>(
            create: (BuildContext _) => getIt<LocationTrackingCubit>()..start()
          ),
          BlocProvider<ProfileCubit>(
            create: (BuildContext _) => getIt<ProfileCubit>()..init()
          ),
          BlocProvider<UnreadNotificationsCountCubit>(
            create: (BuildContext _) => getIt<UnreadNotificationsCountCubit>()..refresh()
          ),
          BlocProvider<OrdersStatisticsCubit>(
            create: (BuildContext _) => getIt<OrdersStatisticsCubit>()..init()
          ),
          BlocProvider<OrdersCubit>(
            create: (BuildContext _) => getIt<OrdersCubit>()..init()
          )
        ],
        child: const MainPage()
      )
    );
  }

  static MaterialPageRoute<T> _materialPageRoute<T>(Widget view)
  => MaterialPageRoute<T>(builder: (BuildContext _) => view);
}
