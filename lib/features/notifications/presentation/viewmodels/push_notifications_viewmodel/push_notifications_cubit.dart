import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/entities/push_notification_entity.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/services/push_notifications_service.dart';
import '../../../domain/usecases/register_device_usecase.dart';
import 'push_notifications_state.dart';

/// Gets the backend's notifications to this device while the rider is logged in, and reports them
/// to the pages: each received or opened one is a new state.
/// Provided above every page, since the order's page reacts to them too.
final class PushNotificationsCubit extends Cubit<PushNotificationsState>{
  final PushNotificationsService _pushNotificationsService;
  final RegisterDeviceUsecase _registerDeviceUsecase;
  final List<StreamSubscription<Object>> _subscriptions = <StreamSubscription<Object>>[];
  /// The device's id the backend already has, so it isn't sent twice when Firebase reports it as well.
  String? _registeredFid;

  PushNotificationsCubit({
    required this._pushNotificationsService,
    required this._registerDeviceUsecase
  }): super(const PushNotificationsInitialState());

  bool get _isStarted => _subscriptions.isNotEmpty;

  /// Called on every login and launch, so the backend always has this device's id for the logged in rider.
  Future<void> start() async{
    if(isClosed || _isStarted)
      return;

    _subscriptions.addAll(<StreamSubscription<Object>>[
      // First, so the tap that launched the app isn't missed while asking for the permission.
      _pushNotificationsService.opened.listen(_onOpened),
      _pushNotificationsService.received.listen(_onReceived),
      // Before registering, since the registrations that come before anyone listens are dropped.
      _pushNotificationsService.registrations.listen(_registerDevice)
    ]);

    // Registered even when refused, so the notifications show up once the rider allows them in the settings.
    await _pushNotificationsService.requestPermission();
    if(!_isStarted)
      return;
    final String? fid = await _pushNotificationsService.register();
    if(fid != null && _isStarted)
      await _registerDevice(fid);
  }

  /// On logout, where the device is unregistered, so nothing registers it again.
  void stop(){
    for(final StreamSubscription<Object> subscription in _subscriptions)
      subscription.cancel();
    _subscriptions.clear();
    // The next rider to log in must register it for themselves.
    _registeredFid = null;
  }

  // A failure is left for the next launch or registration, which send it again.
  Future<void> _registerDevice(String fid) async{
    if(fid == _registeredFid)
      return;
    // Set before the request, so the same id reported meanwhile isn't sent in parallel.
    _registeredFid = fid;
    final Either<Failure, Unit> result = await _registerDeviceUsecase(fid);
    if(result.isLeft() && _registeredFid == fid)
      _registeredFid = null;
  }

  void _onReceived(PushNotificationEntity notification){
    if(!isClosed)
      emit(PushNotificationReceivedState(
        notification,
        isShownBySystem: _pushNotificationsService.isShownWhileOpen
      ));
  }

  void _onOpened(PushNotificationEntity notification){
    if(!isClosed)
      emit(PushNotificationOpenedState(notification));
  }

  @override
  Future<void> close(){
    stop();
    return super.close();
  }
}
