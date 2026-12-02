import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

import 'auth_controller.dart';
import 'config/brand/app_brand.dart';
import 'core/constants/google_maps_config.dart';
import 'core/network/auth_interceptor.dart';
import 'core/network/request_guard.dart';
import 'core/services/external_launcher.dart';
import 'core/services/location_service.dart';
import 'core/services/network_info.dart';
import 'core/utils/api_endpoints.dart';
import 'core/utils/app_locales.dart';
import 'features/directions/data/datasources/directions_remote_datasource.dart';
import 'features/directions/data/repositories/directions_repository_impl.dart';
import 'features/directions/domain/repositories/directions_repository.dart';
import 'features/directions/domain/usecases/get_route_usecase.dart';
import 'features/directions/presentation/viewmodels/directions_viewmodel/directions_cubit.dart';
import 'features/orders/domain/entities/delivery_address_entity.dart';
import 'features/tracking/data/datasources/tracking_remote_datasource.dart';
import 'features/tracking/data/repositories/tracking_repository_impl.dart';
import 'features/tracking/domain/repositories/tracking_repository.dart';
import 'features/tracking/domain/usecases/send_rider_location_usecase.dart';
import 'features/tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_cubit.dart';
import 'l10n/app_localizations.dart';
import 'features/auth/data/datasources/auth_local_datasource.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/repositories/auth_repository.dart';
import 'features/auth/domain/usecases/login_usecase.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';
import 'features/auth/presentation/viewmodels/login_viewmodel/login_cubit.dart';
import 'features/orders/data/datasources/orders_remote_datasource.dart';
import 'features/orders/data/repositories/orders_repository_impl.dart';
import 'features/orders/domain/repositories/orders_repository.dart';
import 'features/orders/domain/usecases/get_not_delivered_reasons_usecase.dart';
import 'features/orders/domain/usecases/get_order_details_usecase.dart';
import 'features/orders/domain/usecases/get_orders_statistics_usecase.dart';
import 'features/orders/domain/usecases/get_orders_usecase.dart';
import 'features/orders/domain/usecases/mark_order_as_delivered_usecase.dart';
import 'features/orders/domain/usecases/mark_order_as_not_delivered_usecase.dart';
import 'features/orders/domain/usecases/mark_order_as_on_the_way_usecase.dart';
import 'features/orders/domain/usecases/mark_order_as_picked_up_usecase.dart';
import 'features/orders/presentation/viewmodels/not_delivered_reasons_viewmodel/not_delivered_reasons_cubit.dart';
import 'features/orders/presentation/viewmodels/order_delivery_viewmodel/order_delivery_cubit.dart';
import 'features/orders/presentation/viewmodels/order_details_viewmodel/order_details_cubit.dart';
import 'features/orders/presentation/viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import 'features/orders/presentation/viewmodels/orders_viewmodel/orders_cubit.dart';
import 'features/profile/data/datasources/profile_remote_datasource.dart';
import 'features/profile/data/repositories/profile_repository_impl.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'features/profile/domain/usecases/get_profile_usecase.dart';
import 'features/profile/presentation/viewmodels/profile_viewmodel/profile_cubit.dart';

final GetIt getIt = GetIt.instance;

/// The [Dio] that calls Google's APIs.
const String googleMapsDioName = "googleMaps";

/// Returns the remembered rider's access token, null when the rider has to log in.
Future<String?> setupDependencyInjection() async{
  // Core
  const FlutterSecureStorage secureStorage = FlutterSecureStorage();
  getIt.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);
  getIt.registerLazySingleton<Connectivity>(() => Connectivity());
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(getIt<Connectivity>()));
  getIt.registerLazySingleton<RequestGuard>(() => RequestGuardImpl(getIt<NetworkInfo>()));
  getIt.registerLazySingleton<ExternalLauncher>(() => const ExternalLauncherImpl());
  getIt.registerLazySingleton<LocationService>(() => LocationServiceImpl(
    notificationTitle: AppBrand.name,
    // No context here, and the app is in Arabic only for now.
    notificationText: lookupAppLocalizations(const Locale(AppLocales.ar)).locationSharingNotification
  ));

  getIt.registerLazySingleton<AuthLocalDatasource>(() => AuthLocalDatasourceImpl(getIt<FlutterSecureStorage>()));
  final String? accessToken = await getIt<AuthLocalDatasource>().accessToken;

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiEndpoints.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: <String, dynamic>{
        "Accept": "application/json",
        "Accept-Language": AppLocales.ar,
        "Authorization": ?(accessToken == null ? null : "Bearer $accessToken")
      }
    )
  );
  dio.interceptors.addAll(<Interceptor>[
    AuthInterceptor(onSessionExpired: () => getIt<AuthCubit>().unauthenticate()),
    if(kDebugMode) LogInterceptor(requestBody: true, responseBody: true)
  ]);
  getIt.registerLazySingleton<Dio>(() => dio);

  // Google's own APIs, apart from the backend's client so neither gets the other's headers.
  // A warning, not an assertion: only the route needs the key, the rest of the app works without it.
  if(kDebugMode && GoogleMapsConfig.apiKey.isEmpty)
    debugPrint("MAPS_API_KEY is missing, the route won't load. Run the app with --dart-define-from-file=.env");
  final Dio googleMapsDio = Dio(
    BaseOptions(
      baseUrl: GoogleMapsConfig.routesBaseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: <String, dynamic>{"X-Goog-Api-Key": GoogleMapsConfig.apiKey}
    )
  );
  if(kDebugMode)
    googleMapsDio.interceptors.add(LogInterceptor(requestBody: true, responseBody: true));
  getIt.registerLazySingleton<Dio>(() => googleMapsDio, instanceName: googleMapsDioName);

  // Datasources
  getIt.registerLazySingleton<AuthRemoteDatasource>(() => AuthRemoteDatasourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<ProfileRemoteDatasource>(() => ProfileRemoteDatasourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<OrdersRemoteDatasource>(() => OrdersRemoteDatasourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<TrackingRemoteDatasource>(() => TrackingRemoteDatasourceImpl(getIt<Dio>()));
  getIt.registerLazySingleton<DirectionsRemoteDatasource>(
    () => DirectionsRemoteDatasourceImpl(getIt<Dio>(instanceName: googleMapsDioName))
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepositoryImpl(
    requestGuard: getIt<RequestGuard>(),
    remoteDatasource: getIt<AuthRemoteDatasource>(),
    localDatasource: getIt<AuthLocalDatasource>()
  ));
  getIt.registerLazySingleton<ProfileRepository>(() => ProfileRepositoryImpl(
    requestGuard: getIt<RequestGuard>(),
    remoteDatasource: getIt<ProfileRemoteDatasource>()
  ));
  getIt.registerLazySingleton<OrdersRepository>(() => OrdersRepositoryImpl(
    requestGuard: getIt<RequestGuard>(),
    remoteDatasource: getIt<OrdersRemoteDatasource>(),
    locationService: getIt<LocationService>()
  ));
  getIt.registerLazySingleton<TrackingRepository>(() => TrackingRepositoryImpl(
    requestGuard: getIt<RequestGuard>(),
    remoteDatasource: getIt<TrackingRemoteDatasource>()
  ));
  getIt.registerLazySingleton<DirectionsRepository>(() => DirectionsRepositoryImpl(
    requestGuard: getIt<RequestGuard>(),
    remoteDatasource: getIt<DirectionsRemoteDatasource>()
  ));

  // Usecases
  getIt.registerLazySingleton<LoginUsecase>(() => LoginUsecase(getIt<AuthRepository>()));
  getIt.registerLazySingleton<LogoutUsecase>(() => LogoutUsecase(getIt<AuthRepository>()));
  getIt.registerLazySingleton<GetProfileUsecase>(() => GetProfileUsecase(getIt<ProfileRepository>()));
  getIt.registerLazySingleton<GetOrdersUsecase>(() => GetOrdersUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<GetOrdersStatisticsUsecase>(() => GetOrdersStatisticsUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<GetOrderDetailsUsecase>(() => GetOrderDetailsUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<MarkOrderAsPickedUpUsecase>(() => MarkOrderAsPickedUpUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<MarkOrderAsOnTheWayUsecase>(() => MarkOrderAsOnTheWayUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<MarkOrderAsDeliveredUsecase>(() => MarkOrderAsDeliveredUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<MarkOrderAsNotDeliveredUsecase>(() => MarkOrderAsNotDeliveredUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<GetNotDeliveredReasonsUsecase>(() => GetNotDeliveredReasonsUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<SendRiderLocationUsecase>(() => SendRiderLocationUsecase(getIt<TrackingRepository>()));
  getIt.registerLazySingleton<GetRouteUsecase>(() => GetRouteUsecase(getIt<DirectionsRepository>()));

  // Viewmodels
  getIt.registerLazySingleton<AuthCubit>(() => AuthCubit(getIt<LogoutUsecase>()));
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt<LoginUsecase>()));
  getIt.registerFactory<ProfileCubit>(() => ProfileCubit(getIt<GetProfileUsecase>()));
  getIt.registerFactory<OrdersCubit>(() => OrdersCubit(getIt<GetOrdersUsecase>()));
  getIt.registerFactory<OrdersStatisticsCubit>(() => OrdersStatisticsCubit(getIt<GetOrdersStatisticsUsecase>()));
  getIt.registerFactoryParam<OrderDetailsCubit, int, void>(
    (int orderId, void _) => OrderDetailsCubit(getIt<GetOrderDetailsUsecase>(), orderId: orderId)
  );
  getIt.registerFactoryParam<OrderDeliveryCubit, int, void>(
    (int orderId, void _) => OrderDeliveryCubit(
      markOrderAsPickedUpUsecase: getIt<MarkOrderAsPickedUpUsecase>(),
      markOrderAsOnTheWayUsecase: getIt<MarkOrderAsOnTheWayUsecase>(),
      markOrderAsDeliveredUsecase: getIt<MarkOrderAsDeliveredUsecase>(),
      markOrderAsNotDeliveredUsecase: getIt<MarkOrderAsNotDeliveredUsecase>(),
      orderId: orderId
    )
  );
  getIt.registerFactory<NotDeliveredReasonsCubit>(() => NotDeliveredReasonsCubit(getIt<GetNotDeliveredReasonsUsecase>()));
  getIt.registerFactory<LocationTrackingCubit>(() => LocationTrackingCubit(
    locationService: getIt<LocationService>(),
    sendRiderLocationUsecase: getIt<SendRiderLocationUsecase>()
  ));
  getIt.registerFactoryParam<DirectionsCubit, DeliveryAddressEntity, void>(
    (DeliveryAddressEntity destination, void _) => DirectionsCubit(getIt<GetRouteUsecase>(), destination: destination)
  );

  return accessToken;
}
