import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/numerical_values.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/safe_bottom_padding.dart';
import '../../../../core/widgets/failure_place_holder.dart';
import '../../domain/entities/rider_entity.dart';
import '../viewmodels/profile_viewmodel/profile_cubit.dart';
import '../viewmodels/profile_viewmodel/profile_state.dart';
import '../widgets/account_menu.dart';
import '../widgets/app_version_label.dart';
import '../widgets/logout_button.dart';
import '../widgets/rider_profile_card.dart';

/// The rider's own data, the app's other pages, and the way out of the app.
final class const ProfileTab({super.key}) extends StatelessWidget {

  @override
  Scaffold build(BuildContext context)
  => Scaffold(
    appBar: AppBar(title: Text(context.l10n.account)),
    body: RefreshIndicator(
      onRefresh: context.read<ProfileCubit>().init,
      child: ListView(
        // So it can always be pulled to refresh, though it never fills the screen.
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(pageContentPadding).withSafeBottom(context),
        children: <Widget>[
          BlocBuilder<ProfileCubit, ProfileState>(
            builder: (BuildContext context, ProfileState state)
            => switch(state){
              ProfileGetSuccessState(:final RiderEntity rider) => RiderProfileCard(rider),
              ProfileGetFailureState(:final Failure failure) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 32.0),
                child: FailurePlaceHolder(
                  failure: failure,
                  onRetry: context.read<ProfileCubit>().init
                )
              ),
              ProfileInitialState() || ProfileLoadingState() => const Padding(
                padding: EdgeInsets.symmetric(vertical: 64.0),
                child: Center(child: CircularProgressIndicator())
              )
            }
          ),
          const SizedBox(height: defaultItemsSeparator),
          // Outside the builder, as the rest, so they're there even when the profile doesn't load.
          const AccountMenu(),
          const SizedBox(height: 24.0),
          const LogoutButton(),
          const SizedBox(height: defaultItemsSeparator),
          const AppVersionLabel()
        ]
      )
    )
  );
}
