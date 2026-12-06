import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'auth_controller.dart';
import 'config/brand/app_brand.dart';
import 'config/routing/on_generate_route.dart';
import 'config/routing/routes.dart';
import 'config/theming/light_theme.dart';
import 'core/utils/app_locales.dart';
import 'di.dart';
import 'features/notifications/presentation/viewmodels/push_notifications_viewmodel/push_notifications_cubit.dart';
import 'firebase_options.dart';
import 'l10n/app_localizations.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
  // Before anything reaches for the notifications.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  final String? accessToken = await setupDependencyInjection();
  await SystemChrome.setPreferredOrientations(const <DeviceOrientation>[
    .portraitUp,
    .portraitDown
  ]);

  runApp(MyApp(accessToken == null ? Routes.login : Routes.main));
}

final class const MyApp(final String _initialRoute, {super.key}) extends StatelessWidget {
  static final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  MultiBlocProvider build(BuildContext context)
  => MultiBlocProvider(
    providers: <BlocProvider>[
      BlocProvider<AuthCubit>.value(value: getIt<AuthCubit>()),
      // Started and stopped by the main page, which is there exactly while the rider is logged in.
      BlocProvider<PushNotificationsCubit>.value(value: getIt<PushNotificationsCubit>())
    ],
    child: BlocListener<AuthCubit, AuthState>(
      listener: (BuildContext context, AuthState state){
        if(state is UnauthenticateSuccessState)
          _navigatorKey.currentState!.pushNamedAndRemoveUntil<void>(
            Routes.login,
            (Route<dynamic> _) => false
          );
      },
      child: MaterialApp(
        title: AppBrand.name,
        debugShowCheckedModeBanner: false,
        navigatorKey: _navigatorKey,
        theme: lightTheme,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        initialRoute: _initialRoute,
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates
        ],
        locale: const Locale(AppLocales.ar),
        supportedLocales: const <Locale>[
          Locale(AppLocales.ar),
          Locale(AppLocales.en)
        ]
      )
    )
  );
}