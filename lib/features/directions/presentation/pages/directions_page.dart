import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/entities/device_position_entity.dart';
import '../../../../core/enums/location_access.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/failure_place_holder.dart';
import '../../../../core/widgets/location_access_placeholder.dart';
import '../../../../di.dart';
import '../../../orders/domain/entities/delivery_address_entity.dart';
import '../viewmodels/directions_viewmodel/directions_cubit.dart';
import '../viewmodels/directions_viewmodel/directions_state.dart';
import '../widgets/directions_map.dart';
import '../widgets/route_summary_panel.dart';

/// The way from the rider to the customer, followed live inside the app.
final class const DirectionsPage(final DeliveryAddressEntity _destination, {super.key}) extends StatefulWidget {

  @override
  State<DirectionsPage> createState() => _DirectionsPageState();
}

final class _DirectionsPageState extends State<DirectionsPage> {
  final LocationService _locationService = getIt<LocationService>();
  /// Null while it's being checked.
  final ValueNotifier<LocationAccess?> _access = ValueNotifier<LocationAccess?>(null);
  final ValueNotifier<DevicePositionEntity?> _riderPosition = ValueNotifier<DevicePositionEntity?>(null);
  StreamSubscription<DevicePositionEntity>? _positionSubscription;
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState(){
    super.initState();
    // Checks again when the rider is back from the settings.
    _lifecycleListener = AppLifecycleListener(onResume: _onResume);
    _followRider();
  }

  @override
  void dispose(){
    _positionSubscription?.cancel();
    _lifecycleListener.dispose();
    _access.dispose();
    _riderPosition.dispose();
    super.dispose();
  }

  Future<void> _followRider() async{
    final LocationAccess access = await _locationService.requestAccess();
    if(!mounted) return;

    _access.value = access;
    if(access != .granted || _positionSubscription != null)
      return;

    _positionSubscription = _locationService.positions.listen(
      _onPositionChanged,
      onError: _onPositionsFailed
    );
    // Known already when the rider is being tracked, so the route doesn't wait for the next update.
    if(_locationService.lastPosition case final DevicePositionEntity position)
      _onPositionChanged(position);
  }

  void _onPositionChanged(DevicePositionEntity position){
    _riderPosition.value = position;
    context.read<DirectionsCubit>().onRiderMoved(position.point);
  }

  Future<void> _onPositionsFailed(Object _) async{
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    final LocationAccess access = await _locationService.checkAccess();
    // Still granted means the device couldn't locate itself, mostly with the location being turned off meanwhile.
    if(mounted)
      _access.value = access == .granted ? .serviceDisabled : access;
  }

  void _onResume(){
    if(_access.value case final LocationAccess access when access != .granted)
      _followRider();
  }

  void _fixAccess(LocationAccess access){
    if(access == .denied)
      _followRider();
    else
      _locationService.openSettings(access);
  }

  @override
  Scaffold build(BuildContext context)
  => Scaffold(
    appBar: AppBar(title: Text(context.l10n.routeToCustomer)),
    body: ValueListenableBuilder<LocationAccess?>(
      valueListenable: _access,
      builder: (BuildContext context, LocationAccess? access, Widget? _)
      => switch(access){
        null => const Center(child: CircularProgressIndicator()),
        LocationAccess.granted => BlocBuilder<DirectionsCubit, DirectionsState>(
          builder: (BuildContext context, DirectionsState state)
          => switch(state){
            DirectionsInitialState() => const _LocatingRider(),
            RouteGetFailureState(:final Failure failure) => Center(
              child: Padding(
                padding: const EdgeInsets.all(pageContentPadding),
                child: FailurePlaceHolder(
                  failure: failure,
                  onRetry: context.read<DirectionsCubit>().retry
                )
              )
            ),
            RouteLoadingState() || RouteGetSuccessState() => Column(
              children: <Widget>[
                Expanded(
                  child: DirectionsMap(
                    state is RouteGetSuccessState ? state : null,
                    riderPosition: _riderPosition,
                    address: widget._destination
                  )
                ),
                RouteSummaryPanel(state, address: widget._destination)
              ]
            )
          }
        ),
        final LocationAccess access => Center(
          child: Padding(
            padding: const EdgeInsets.all(pageContentPadding),
            child: LocationAccessPlaceholder(access, onFix: () => _fixAccess(access))
          )
        )
      }
    )
  );
}

final class const _LocatingRider() extends StatelessWidget {

  @override
  Center build(BuildContext context)
  => Center(
    child: Column(
      mainAxisSize: .min,
      spacing: 16.0,
      children: <Widget>[
        const CircularProgressIndicator(),
        Text(
          context.l10n.locatingYou,
          style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
        )
      ]
    )
  );
}
