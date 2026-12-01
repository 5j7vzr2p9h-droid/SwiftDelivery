import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../auth_controller.dart';
import '../../../../config/routing/routes.dart';
import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/utils/validators.dart';
import '../viewmodels/login_viewmodel/login_cubit.dart';
import '../viewmodels/login_viewmodel/login_state.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/login_illustration.dart';
import '../widgets/password_field.dart';
import '../widgets/remember_me_checkbox.dart';

final class const LoginPage({super.key}) extends StatefulWidget {

  @override
  State<LoginPage> createState() => _LoginPageState();
}

final class _LoginPageState extends State<LoginPage> {
  static const double _formHorizontalPadding = 40.0;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneController = TextEditingController(),
    _passwordController = TextEditingController();
  final ValueNotifier<bool> _rememberMe = ValueNotifier<bool>(true);

  @override
  void dispose(){
    _phoneController.dispose();
    _passwordController.dispose();
    _rememberMe.dispose();
    super.dispose();
  }

  void _login(){
    if(_formKey.currentState!.validate())
      context.read<LoginCubit>().login(
        phone: _phoneController.text.trim(),
        password: _passwordController.text,
        rememberMe: _rememberMe.value
      );
  }

  @override
  Scaffold build(BuildContext context)
  => Scaffold(
    backgroundColor: Theme.of(context).colorScheme.surface,
    body: SafeArea(
      bottom: false,
      child: BlocConsumer<LoginCubit, LoginState>(
        listener: (BuildContext context, LoginState state){
          if(state is LoginSuccessState){
            context.read<AuthCubit>().authenticated();
            Navigator.pushReplacementNamed<void, void>(context, Routes.main);
          }
          else if(state is LoginFailureState)
            SnackBarMessage.showErrorMessage(context, state.failure.mapFailureToMessage(context));
        },
        builder: (BuildContext context, LoginState state)
        => LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints)
          => SingleChildScrollView(
            child: ConstrainedBox(
              // As tall as the screen at least, so the content can sit at its bottom like the design,
              // and it scrolls when it doesn't fit (e.g. while the keyboard is open).
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisAlignment: .end,
                  crossAxisAlignment: .stretch,
                  children: <Widget>[
                    const SizedBox(height: 24.0),
                    const LoginIllustration(),
                    const SizedBox(height: 32.0),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: _formHorizontalPadding),
                      child: Column(
                        crossAxisAlignment: .stretch,
                        children: <Widget>[
                          Text(
                            context.l10n.login,
                            textAlign: .center,
                            style: TextStyles.font28Weight800
                          ),
                          const SizedBox(height: 8.0),
                          Text(
                            context.l10n.loginSubtitle,
                            textAlign: .center,
                            style: TextStyles.font16Weight400.copyWith(color: AppColors.of(context).subtitle)
                          ),
                          const SizedBox(height: 28.0),
                          AuthTextField(
                            enabled: state is! LoginLoadingState,
                            textController: _phoneController,
                            hint: context.l10n.phoneNumber,
                            icon: Icons.person_rounded,
                            keyboardType: TextInputType.text,
                            validator: (String? v) => (v == null || v.trim().isEmpty) ? context.l10n.phoneIsRequired : null
                          ),
                          const SizedBox(height: 16.0),
                          PasswordField(
                            enabled: state is! LoginLoadingState,
                            textController: _passwordController,
                            onSubmitted: (String _) => _login()
                          ),
                          const SizedBox(height: 16.0),
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: RememberMeCheckbox(_rememberMe)
                          ),
                          const SizedBox(height: 28.0),
                          ElevatedButton(
                            onPressed: state is LoginLoadingState ? null : _login,
                            style: ElevatedButton.styleFrom(textStyle: TextStyles.font20Weight700),
                            child: state is LoginLoadingState
                              ? const SizedBox.square(
                                dimension: 24.0,
                                child: CircularProgressIndicator(strokeWidth: 2.5)
                              )
                              : Text(context.l10n.login)
                          )
                        ]
                      )
                    ),
                    SizedBox(height: 40.0 + MediaQuery.paddingOf(context).bottom)
                  ]
                )
              )
            )
          )
        )
      )
    )
  );
}
