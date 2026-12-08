// Renders the stores' screenshots from the app's real screens, filled with made-up data.
//
//   flutter test tool/store_screenshots/store_screenshots_test.dart
//
// They're written to store_screenshots/<device>/, at the sizes App Store Connect and Google Play ask for,
// with Google Play's 512 × 512 icon and 1024 × 500 feature graphic in store_screenshots/google_play/.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/auth_controller.dart';
import 'package:white_label_delivery/config/routing/on_generate_route.dart';
import 'package:white_label_delivery/config/routing/routes.dart';
import 'package:white_label_delivery/config/theming/light_theme.dart';
import 'package:white_label_delivery/core/enums/statement_period.dart';
import 'package:white_label_delivery/core/services/external_launcher.dart';
import 'package:white_label_delivery/core/services/location_service.dart';
import 'package:white_label_delivery/core/services/push_notifications_service.dart';
import 'package:white_label_delivery/core/utils/app_locales.dart';
import 'package:white_label_delivery/di.dart';
import 'package:white_label_delivery/features/auth/domain/repositories/auth_repository.dart';
import 'package:white_label_delivery/features/auth/domain/usecases/logout_usecase.dart';
import 'package:white_label_delivery/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/mark_all_notifications_as_read_usecase.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/mark_notifications_as_read_usecase.dart';
import 'package:white_label_delivery/features/notifications/domain/usecases/register_device_usecase.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/notifications_viewmodel/notifications_cubit.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_cubit.dart';
import 'package:white_label_delivery/features/notifications/presentation/viewmodels/unread_notifications_count_viewmodel/unread_notifications_count_cubit.dart';
import 'package:white_label_delivery/features/home/presentation/viewmodels/current_orders_viewmodel/current_orders_cubit.dart';
import 'package:white_label_delivery/features/orders/domain/repositories/orders_repository.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/get_not_delivered_reasons_usecase.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/get_order_details_usecase.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/get_orders_statistics_usecase.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/get_orders_usecase.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/mark_order_as_delivered_usecase.dart';
import 'package:white_label_delivery/features/orders/domain/usecases/mark_order_as_not_delivered_usecase.dart';
import 'package:white_label_delivery/features/orders/presentation/viewmodels/not_delivered_reasons_viewmodel/not_delivered_reasons_cubit.dart';
import 'package:white_label_delivery/features/orders/presentation/viewmodels/order_delivery_viewmodel/order_delivery_cubit.dart';
import 'package:white_label_delivery/features/orders/presentation/viewmodels/order_details_viewmodel/order_details_cubit.dart';
import 'package:white_label_delivery/features/orders/presentation/viewmodels/orders_statistics_viewmodel/orders_statistics_cubit.dart';
import 'package:white_label_delivery/features/orders/presentation/viewmodels/orders_viewmodel/orders_cubit.dart';
import 'package:white_label_delivery/features/orders/presentation/widgets/order_delivery_bottom_bar.dart';
import 'package:white_label_delivery/features/profile/domain/repositories/profile_repository.dart';
import 'package:white_label_delivery/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:white_label_delivery/features/profile/presentation/viewmodels/profile_viewmodel/profile_cubit.dart';
import 'package:white_label_delivery/features/reports/domain/repositories/reports_repository.dart';
import 'package:white_label_delivery/features/reports/domain/usecases/get_account_statement_usecase.dart';
import 'package:white_label_delivery/features/reports/presentation/viewmodels/account_statement_viewmodel/account_statement_cubit.dart';
import 'package:white_label_delivery/features/reports/presentation/widgets/statement_period_bar.dart';
import 'package:white_label_delivery/features/root/presentation/widgets/app_bottom_navigation_bar.dart';
import 'package:white_label_delivery/features/tracking/domain/repositories/tracking_repository.dart';
import 'package:white_label_delivery/features/tracking/domain/usecases/send_rider_location_usecase.dart';
import 'package:white_label_delivery/features/tracking/presentation/viewmodels/location_tracking_viewmodel/location_tracking_cubit.dart';
import 'package:white_label_delivery/l10n/app_localizations.dart';

import 'sample_data.dart';
import 'store_frame.dart';

const String _outputDirectory = "store_screenshots";
final GlobalKey _canvasKey = GlobalKey();
final AppLocalizations _l10n = lookupAppLocalizations(const Locale(AppLocales.ar));

/// One screenshot: where the app opens, what's tapped then, and its caption.
final class _Scene {
  final String name, title, subtitle;
  final List<RouteSettings> routes;
  final Future<void> Function(WidgetTester tester)? act;
  final bool isStatusBarOverDim;

  const _Scene({
    required this.name,
    required this.title,
    required this.subtitle,
    this.routes = const <RouteSettings>[RouteSettings(name: Routes.main)],
    this.act,
    this.isStatusBarOverDim = false
  });
}

final List<_Scene> _scenes = <_Scene>[
  const _Scene(
    name: "1_home",
    title: "يومك في شاشة واحدة",
    subtitle: "ملخص يومك وطلباتك الحالية في لمحة"
  ),
  _Scene(
    name: "2_orders",
    title: "كل طلباتك منظمة",
    subtitle: "ابحث وتنقّل بين الطلبات الجارية والمنتهية",
    act: (WidgetTester tester) => _tapIn<AppBottomNavigationBar>(tester, _l10n.orders)
  ),
  const _Scene(
    name: "3_order_details",
    title: "تفاصيل الطلب كاملة",
    subtitle: "العميل والعنوان والأصناف والمبلغ المستحق",
    routes: <RouteSettings>[
      RouteSettings(name: Routes.main),
      RouteSettings(name: Routes.orderDetails, arguments: 1)
    ]
  ),
  _Scene(
    name: "4_delivered",
    title: "سلّم بضغطة واحدة",
    subtitle: "سجّل التسليم أو سبب عدم التسليم في ثوانٍ",
    routes: const <RouteSettings>[
      RouteSettings(name: Routes.main),
      RouteSettings(name: Routes.orderDetails, arguments: 1)
    ],
    act: (WidgetTester tester) => _tapIn<OrderDeliveryBottomBar>(tester, _l10n.delivered),
    isStatusBarOverDim: true
  ),
  _Scene(
    name: "5_reports",
    title: "كشف حسابك أول بأول",
    subtitle: "المحصّل والتسويات والمتبقي معك لأي فترة",
    act: (WidgetTester tester) async{
      await _tapIn<AppBottomNavigationBar>(tester, _l10n.reports);
      await _tapIn<StatementPeriodBar>(tester, _l10n.periodLast7Days);
    }
  )
];

void main(){
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async{
    final String flutterRoot = Platform.environment["FLUTTER_ROOT"]!;
    final String materialFonts = "$flutterRoot/bin/cache/artifacts/material_fonts";
    await _loadFont("Ooredoo", <String>["assets/fonts/Ooredoo-Regular.ttf", "assets/fonts/Ooredoo-Heavy.ttf"]);
    await _loadFont("AppIcons", <String>["assets/fonts/AppIcons.ttf"]);
    await _loadFont("MaterialIcons", <String>["$materialFonts/materialicons-regular.otf"]);
    await _loadFont("StatusBar", <String>["$materialFonts/roboto-medium.ttf", "$materialFonts/roboto-bold.ttf"]);
  });

  testWidgets("google_play icon", (WidgetTester tester) async{
    const double size = 512.0;
    tester.view.physicalSize = const Size(size, size);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final ui.Image icon = (await _decode(tester, "assets/icon/app_icon.png"))!;

    // Square and full-bleed: Play rounds its corners itself.
    await tester.pumpWidget(
      RepaintBoundary(
        key: _canvasKey,
        child: RawImage(image: icon, width: size, height: size, fit: BoxFit.cover, filterQuality: FilterQuality.high)
      )
    );
    await _capture(tester, "$_outputDirectory/google_play/icon_512.png", 1.0);
  });

  testWidgets("google_play feature_graphic", (WidgetTester tester) async{
    tester.view.physicalSize = FeatureGraphic.canvas * FeatureGraphic.pixelRatio;
    tester.view.devicePixelRatio = FeatureGraphic.pixelRatio;
    addTearDown(tester.view.reset);
    await _setUpDependencies();
    final ui.Image logo = (await _decode(tester, "assets/icon/app_icon.png"))!;

    await tester.pumpWidget(
      RepaintBoundary(
        key: _canvasKey,
        child: FeatureGraphic(
          logo: logo,
          tagline: "طلباتك وتسليمها وكشف حسابك\nفي تطبيق واحد",
          app: const _App(<RouteSettings>[RouteSettings(name: Routes.main)])
        )
      )
    );
    await _settle(tester);
    await _capture(tester, "$_outputDirectory/google_play/feature_graphic_1024x500.png", FeatureGraphic.pixelRatio);

    await tester.pumpWidget(const SizedBox.shrink());
    await getIt.reset();
  }, timeout: const Timeout(Duration(minutes: 3)));

  for(final StoreDevice device in <StoreDevice>[StoreDevice.iPhone, StoreDevice.iPad, StoreDevice.androidPhone])
    for(final _Scene scene in _scenes)
      testWidgets("${device.name} ${scene.name}", (WidgetTester tester) async{
        tester.view.physicalSize = device.canvas * device.pixelRatio;
        tester.view.devicePixelRatio = device.pixelRatio;
        addTearDown(tester.view.reset);
        await _setUpDependencies();

        await tester.pumpWidget(
          RepaintBoundary(
            key: _canvasKey,
            child: StoreFrame(
              device: device,
              title: scene.title,
              subtitle: scene.subtitle,
              isStatusBarOverDim: scene.isStatusBarOverDim,
              app: _App(scene.routes)
            )
          )
        );
        await _settle(tester);
        if(scene.act case final Future<void> Function(WidgetTester) act){
          await act(tester);
          await _settle(tester);
        }

        await _capture(tester, "$_outputDirectory/${device.name}/${scene.name}.png", device.pixelRatio);

        // Closes the cubits, and their timers with them.
        await tester.pumpWidget(const SizedBox.shrink());
        await getIt.reset();
      }, timeout: const Timeout(Duration(minutes: 3)));
}

final class _App extends StatelessWidget {
  final List<RouteSettings> routes;

  const _App(this.routes);

  @override
  Widget build(BuildContext context)
  => MultiBlocProvider(
    providers: <BlocProvider>[
      BlocProvider<AuthCubit>.value(value: getIt<AuthCubit>()),
      BlocProvider<PushNotificationsCubit>.value(value: getIt<PushNotificationsCubit>())
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: lightTheme,
      onGenerateRoute: AppRoutes.onGenerateRoute,
      onGenerateInitialRoutes: (String _) => <Route<dynamic>>[
        for(final RouteSettings route in routes) AppRoutes.onGenerateRoute(route)
      ],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates
      ],
      locale: const Locale(AppLocales.ar),
      supportedLocales: const <Locale>[Locale(AppLocales.ar), Locale(AppLocales.en)]
    )
  );
}

Future<void> _loadFont(String family, List<String> paths) async{
  final FontLoader loader = FontLoader(family);
  for(final String path in paths)
    loader.addFont(File(path).readAsBytes().then((List<int> bytes) => ByteData.sublistView(Uint8List.fromList(bytes))));
  await loader.load();
}

/// Lets the sample data arrive, the pictures load, and the pages' transitions end.
Future<void> _settle(WidgetTester tester) async{
  for(int i = 0; i < 6; i++){
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> _tapIn<T extends Widget>(WidgetTester tester, String text) async{
  await tester.tap(find.descendant(of: find.byType(T), matching: find.text(text)).first);
  await _settle(tester);
}

/// A picture from the disk, decoded outside the test's fake clock.
Future<ui.Image?> _decode(WidgetTester tester, String path)
=> tester.runAsync(() async{
  final ui.Codec codec = await ui.instantiateImageCodec(await File(path).readAsBytes());
  return (await codec.getNextFrame()).image;
});

Future<void> _capture(WidgetTester tester, String path, double pixelRatio) async{
  final RenderRepaintBoundary boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(_canvasKey));
  await tester.runAsync(() async{
    final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
    final ByteData? png = await image.toByteData(format: ui.ImageByteFormat.png);
    final File file = File(path);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(png!.buffer.asUint8List());
    image.dispose();
  });
}

/// The app's dependencies as in di.dart, over the sample data instead of the backend.
Future<void> _setUpDependencies() async{
  await getIt.reset();
  getIt.registerLazySingleton<ExternalLauncher>(() => const ExternalLauncherImpl());
  getIt.registerLazySingleton<LocationService>(() => SampleLocationService());
  getIt.registerLazySingleton<PushNotificationsService>(() => SamplePushNotificationsService());

  getIt.registerLazySingleton<AuthRepository>(() => SampleAuthRepository());
  getIt.registerLazySingleton<ProfileRepository>(() => SampleProfileRepository());
  getIt.registerLazySingleton<OrdersRepository>(() => SampleOrdersRepository());
  getIt.registerLazySingleton<TrackingRepository>(() => SampleTrackingRepository());
  getIt.registerLazySingleton<NotificationsRepository>(() => SampleNotificationsRepository());
  getIt.registerLazySingleton<ReportsRepository>(() => SampleReportsRepository());

  getIt.registerLazySingleton<LogoutUsecase>(() => LogoutUsecase(getIt<AuthRepository>()));
  getIt.registerLazySingleton<GetProfileUsecase>(() => GetProfileUsecase(getIt<ProfileRepository>()));
  getIt.registerLazySingleton<GetOrdersUsecase>(() => GetOrdersUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<GetOrdersStatisticsUsecase>(() => GetOrdersStatisticsUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<GetOrderDetailsUsecase>(() => GetOrderDetailsUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<MarkOrderAsDeliveredUsecase>(() => MarkOrderAsDeliveredUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<MarkOrderAsNotDeliveredUsecase>(() => MarkOrderAsNotDeliveredUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<GetNotDeliveredReasonsUsecase>(() => GetNotDeliveredReasonsUsecase(getIt<OrdersRepository>()));
  getIt.registerLazySingleton<SendRiderLocationUsecase>(() => SendRiderLocationUsecase(getIt<TrackingRepository>()));
  getIt.registerLazySingleton<RegisterDeviceUsecase>(() => RegisterDeviceUsecase(getIt<NotificationsRepository>()));
  getIt.registerLazySingleton<GetNotificationsUsecase>(() => GetNotificationsUsecase(getIt<NotificationsRepository>()));
  getIt.registerLazySingleton<MarkNotificationsAsReadUsecase>(() => MarkNotificationsAsReadUsecase(getIt<NotificationsRepository>()));
  getIt.registerLazySingleton<MarkAllNotificationsAsReadUsecase>(
    () => MarkAllNotificationsAsReadUsecase(getIt<NotificationsRepository>())
  );
  getIt.registerLazySingleton<GetAccountStatementUsecase>(() => GetAccountStatementUsecase(getIt<ReportsRepository>()));

  getIt.registerLazySingleton<AuthCubit>(() => AuthCubit(getIt<LogoutUsecase>()));
  getIt.registerLazySingleton<PushNotificationsCubit>(() => PushNotificationsCubit(
    pushNotificationsService: getIt<PushNotificationsService>(),
    registerDeviceUsecase: getIt<RegisterDeviceUsecase>()
  ));
  getIt.registerFactory<ProfileCubit>(() => ProfileCubit(getIt<GetProfileUsecase>()));
  getIt.registerFactory<UnreadNotificationsCountCubit>(() => UnreadNotificationsCountCubit(getIt<GetNotificationsUsecase>()));
  getIt.registerFactory<NotificationsCubit>(() => NotificationsCubit(
    getNotificationsUsecase: getIt<GetNotificationsUsecase>(),
    markNotificationsAsReadUsecase: getIt<MarkNotificationsAsReadUsecase>(),
    markAllNotificationsAsReadUsecase: getIt<MarkAllNotificationsAsReadUsecase>()
  ));
  getIt.registerFactory<OrdersCubit>(() => OrdersCubit(getIt<GetOrdersUsecase>()));
  getIt.registerFactory<OrdersStatisticsCubit>(() => OrdersStatisticsCubit(getIt<GetOrdersStatisticsUsecase>()));
  getIt.registerFactory<CurrentOrdersCubit>(() => CurrentOrdersCubit(getIt<GetOrdersUsecase>()));
  getIt.registerFactoryParam<AccountStatementCubit, StatementPeriod, void>(
    (StatementPeriod period, void _) => AccountStatementCubit(getIt<GetAccountStatementUsecase>(), period: period)
  );
  getIt.registerFactoryParam<OrderDetailsCubit, int, void>(
    (int orderId, void _) => OrderDetailsCubit(getIt<GetOrderDetailsUsecase>(), orderId: orderId)
  );
  getIt.registerFactoryParam<OrderDeliveryCubit, int, void>(
    (int orderId, void _) => OrderDeliveryCubit(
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
}
