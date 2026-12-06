import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../auth_controller.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/utils/snack_bar_message.dart';
import 'logout_confirmation_dialog.dart';

/// Ends the rider's session once they confirm, the app then goes back to the login (see `MyApp`).
final class const LogoutButton({super.key}) extends StatelessWidget {

  Future<void> _logout(BuildContext context) async{
    if(await LogoutConfirmationDialog.show(context) && context.mounted)
      context.read<AuthCubit>().unauthenticate();
  }

  @override
  BlocConsumer<AuthCubit, AuthState> build(BuildContext context)
  => BlocConsumer<AuthCubit, AuthState>(
    listenWhen: (AuthState _, AuthState current) => current is UnauthenticateFailureState,
    listener: (BuildContext context, AuthState state){
      if(state case UnauthenticateFailureState(:final Failure failure))
        SnackBarMessage.showErrorMessage(context, failure.mapFailureToMessage(context));
    },
    builder: (BuildContext context, AuthState state){
      final bool isLoading = state is UnauthenticateLoadingState;
      final Color errorColor = Theme.of(context).colorScheme.error;
      return OutlinedButton.icon(
        onPressed: isLoading ? null : () => _logout(context),
        style: OutlinedButton.styleFrom(
          foregroundColor: errorColor,
          backgroundColor: Theme.of(context).colorScheme.surface,
          side: BorderSide(color: errorColor.withValues(alpha: 0.4))
        ),
        icon: isLoading
          ? SizedBox.square(
            dimension: 20.0,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: errorColor)
          )
          : const Icon(Icons.logout_rounded),
        label: Text(context.l10n.logout)
      );
    }
  );
}
