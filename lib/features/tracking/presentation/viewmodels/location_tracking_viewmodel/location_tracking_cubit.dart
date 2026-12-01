import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/entities/device_position_entity.dart';
import '../../../../../core/enums/location_access.dart';
import '../../../../../core/services/location_service.dart';
import '../../../domain/usecases/send_rider_location_usecase.dart';
import 'location_tracking_state.dart';

/// Sends the rider's location to the server every [sendInterval] while they're logged in,
/// in the background as well, so the dispatch follows them.
final class LocationTrackingCubit extends Cubit<LocationTrackingState>{
  static const Duration sendInterval = Duration(seconds: 30);

  final LocationService _locationService;
  final SendRiderLocationUsecase _sendRiderLocationUsecase;
  StreamSubscription<DevicePositionEntity>? _positionSubscription;
  Timer? _sendTimer;
  DevicePositionEntity? _latestPosition;
  bool _isSending = false;

  LocationTrackingCubit({
    required this._locationService,
    required this._sendRiderLocationUsecase
  }) : super(const LocationTrackingInitialState());

  /// Also the retry once the rider gave the missing access.
  Future<void> start() async{
    if(state is LocationTrackingActiveState)
      return;

    final LocationAccess access = await _locationService.requestAccess();
    if(isClosed || state is LocationTrackingActiveState)
      return;

    if(access != .granted)
      return emit(LocationTrackingUnavailableState(access));

    _positionSubscription = _locationService.positions.listen(
      _onPositionChanged,
      onError: _onPositionsFailed
    );
    // The latest position is sent even when the rider didn't move, so the dispatch knows they're still online.
    _sendTimer = Timer.periodic(sendInterval, (Timer _) => _sendLatestPosition());
    emit(const LocationTrackingActiveState());
  }

  void _onPositionChanged(DevicePositionEntity position){
    final bool isFirstPosition = _latestPosition == null;
    _latestPosition = position;
    // Without waiting for the first interval.
    if(isFirstPosition)
      _sendLatestPosition();
  }

  Future<void> _onPositionsFailed(Object _) async{
    _stop();
    final LocationAccess access = await _locationService.checkAccess();
    if(isClosed) return;
    // Still granted means the device couldn't locate itself, mostly with the location being turned off meanwhile.
    emit(LocationTrackingUnavailableState(access == .granted ? .serviceDisabled : access));
  }

  Future<void> _sendLatestPosition() async{
    final DevicePositionEntity? position = _latestPosition;
    if(position == null || _isSending)
      return;

    _isSending = true;
    // A failure is left for the next interval, which sends a newer position anyway.
    await _sendRiderLocationUsecase(position);
    _isSending = false;
  }

  void _stop(){
    _positionSubscription?.cancel();
    _positionSubscription = null;
    _sendTimer?.cancel();
    _sendTimer = null;
    _latestPosition = null;
  }

  @override
  Future<void> close(){
    _stop();
    return super.close();
  }
}
