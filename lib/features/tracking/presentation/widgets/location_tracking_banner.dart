import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/numerical_values.dart';
import '../../../../core/enums/location_access.dart';
import '../../../../core/extensions/location_access_message.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../di.dart';
import '../viewmodels/location_tracking_viewmodel/location_tracking_cubit.dart';
import '../viewmodels/location_tracking_viewmodel/location_tracking_state.dart';

/// Tells the rider their location isn't being shared, with what turns it back on.
final class const LocationTrackingBanner({super.key}) extends StatelessWidget {

  void _fix(BuildContext context, LocationAccess access){
    if(access == .denied)
      context.read<LocationTrackingCubit>().start();
    else
      getIt<LocationService>().openSettings(access);
  }

  @override
  BlocBuilder<LocationTrackingCubit, LocationTrackingState> build(BuildContext context)
  => BlocBuilder<LocationTrackingCubit, LocationTrackingState>(
    builder: (BuildContext context, LocationTrackingState state)
    => switch(state){
      LocationTrackingUnavailableState(:final LocationAccess access) => ColoredBox(
        color: Theme.of(context).colorScheme.errorContainer,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(pageContentPadding, 8.0, 8.0, 8.0),
          child: Row(
            spacing: 8.0,
            children: <Widget>[
              Icon(Icons.location_off_rounded, color: Theme.of(context).colorScheme.error),
              Expanded(
                child: Text(
                  access.message(context),
                  style: TextStyles.font12Weight700.copyWith(color: Theme.of(context).colorScheme.error)
                )
              ),
              TextButton(
                onPressed: () => _fix(context, access),
                child: Text(access.action(context))
              )
            ]
          )
        )
      ),
      LocationTrackingInitialState() || LocationTrackingActiveState() => const SizedBox.shrink()
    }
  );
}
