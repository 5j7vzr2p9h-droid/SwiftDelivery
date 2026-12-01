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
import 'l10n/app_localizations.dart';

void main() async{
  WidgetsFlutterBinding.ensureInitialized();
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
  BlocProvider<AuthCubit> build(BuildContext context)
  => BlocProvider<AuthCubit>.value(
    value: getIt<AuthCubit>(),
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