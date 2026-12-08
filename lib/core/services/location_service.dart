import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/services.dart' show MethodChannel;
import 'package:geolocator/geolocator.dart';

import '../entities/device_position_entity.dart';
import '../entities/geo_point_entity.dart';
import '../enums/location_access.dart';

/// The device's location, shared by everything that follows the rider.
abstract interface class LocationService {
  /// Asks for the permission unless it was already given, or refused for good.
  Future<LocationAccess> requestAccess();

  /// Like [requestAccess] without asking.
  Future<LocationAccess> checkAccess();

  /// What's missing after the [positions] failed with [error].
  Future<LocationAccess> accessAfter(Object error);

  /// One stream for every listener, the device is followed while at least one listens.
  /// Listen to it once [requestAccess] is granted.
  Stream<DevicePositionEntity> get positions;

  /// The latest of the [positions], null before the first one.
  DevicePositionEntity? get lastPosition;

  /// Gives the missing [access] where it can: Google's dialog turning the location on, else the location settings,
  /// or the app's for a permission refused for good.
  /// True when following can start again right away, a refused permission being asked again by [requestAccess];
  /// otherwise, it's to be checked again on coming back from the settings.
  Future<bool> resolve(LocationAccess access);
}

final class LocationServiceImpl({
  /// Shown on Android while the rider is followed, which keeps the app followed in the background.
  required final String _notificationTitle,
  required final String _notificationText
}) implements LocationService{
  /// Fewer updates while standing still, without missing the turns.
  static const int _distanceFilterInMeters = 5;
  /// Below that, the reported heading is noise.
  static const double _minSpeedForHeading = 1.0;
  /// MainActivity's dialog for the location settings, see there. Android only.
  static const MethodChannel _locationSettingsChannel = MethodChannel('com.swiftdelivery.driver/location_settings');

  Stream<DevicePositionEntity>? _positions;
  DevicePositionEntity? _lastPosition;
  // Asking twice at once throws, which happens when the tracking and the directions page start together.
  Future<LocationAccess>? _pendingRequest;
  // The same for the dialog, which both of them may open.
  Future<bool>? _pendingEnable;

  @override
  DevicePositionEntity? get lastPosition => _lastPosition;

  @override
  Future<LocationAccess> requestAccess()
  => _pendingRequest ??= _requestAccess().whenComplete(() => _pendingRequest = null);

  Future<LocationAccess> _requestAccess() async{
    try{
      if(!await Geolocator.isLocationServiceEnabled())
        return .serviceDisabled;

      LocationPermission permission = await Geolocator.checkPermission();
      if(permission == .denied)
        permission = await Geolocator.requestPermission();
      return _toAccess(permission);
    }catch(_){
      return .denied;
    }
  }

  @override
  Future<LocationAccess> checkAccess() async{
    try{
      if(!await Geolocator.isLocationServiceEnabled())
        return .serviceDisabled;
      return _toAccess(await Geolocator.checkPermission());
    }catch(_){
      return .denied;
    }
  }

  @override
  Future<LocationAccess> accessAfter(Object error) async{
    final LocationAccess access = await checkAccess();
    if(access != .granted)
      return access;
    // With the location on, it's Google Location Accuracy that the stream's high accuracy needs.
    // Any other failure with everything given is mostly the location being turned off meanwhile.
    return error is LocationServiceDisabledException && defaultTargetPlatform == .android ? .accuracyDisabled : .serviceDisabled;
  }

  LocationAccess _toAccess(LocationPermission permission)
  => switch(permission){
    .always || .whileInUse => .granted,
    .deniedForever => .deniedForever,
    .denied || .unableToDetermine => .denied
  };

  @override
  Stream<DevicePositionEntity> get positions => _positions ??= Geolocator
    .getPositionStream(locationSettings: _settings)
    .map<DevicePositionEntity>(_onPositionChanged)
    .asBroadcastStream(
      // Stops following the device once nothing listens, and starts again on the next listener.
      onCancel: (StreamSubscription<DevicePositionEntity> subscription){
        subscription.cancel();
        _positions = null;
      }
    );

  DevicePositionEntity _onPositionChanged(Position position)
  => _lastPosition = DevicePositionEntity(
    point: GeoPointEntity(latitude: position.latitude, longitude: position.longitude),
    // iOS reports -1 when it doesn't know.
    heading: position.speed >= _minSpeedForHeading && position.heading >= 0 ? position.heading : null,
    speed: position.speed < 0 ? 0 : position.speed,
    accuracy: position.accuracy,
    timestamp: position.timestamp
  );

  LocationSettings get _settings => switch(defaultTargetPlatform){
    // MainActivity's dialog asks for the same accuracy and interval, keep them together.
    .android => AndroidSettings(
      accuracy: .high,
      distanceFilter: _distanceFilterInMeters,
      intervalDuration: const Duration(seconds: 3),
      // A foreground service, so the rider is still followed while calling the customer or with the screen off.
      foregroundNotificationConfig: ForegroundNotificationConfig(
        notificationTitle: _notificationTitle,
        notificationText: _notificationText,
        notificationChannelName: _notificationTitle,
        // The white silhouette of the bolt: the launcher icon, the default, shows as a plain circle.
        notificationIcon: const AndroidResource(name: 'ic_notification'),
        enableWakeLock: true,
        setOngoing: true
      )
    ),
    .iOS || .macOS => AppleSettings(
      accuracy: .bestForNavigation,
      activityType: .automotiveNavigation,
      distanceFilter: _distanceFilterInMeters,
      pauseLocationUpdatesAutomatically: false,
      // Needs the "location" background mode in Info.plist.
      allowBackgroundLocationUpdates: true,
      showBackgroundLocationIndicator: true
    ),
    _ => const LocationSettings(accuracy: .high, distanceFilter: _distanceFilterInMeters)
  };

  @override
  Future<bool> resolve(LocationAccess access) async{
    switch(access){
      case .granted || .denied:
        return true;
      case .deniedForever:
        await Geolocator.openAppSettings();
        return false;
      case .serviceDisabled || .accuracyDisabled:
        return _pendingEnable ??= _enableLocation().whenComplete(() => _pendingEnable = null);
    }
  }

  Future<bool> _enableLocation() async{
    if(defaultTargetPlatform == .android){
      try{
        // Null when no dialog can turn it on.
        if(await _locationSettingsChannel.invokeMethod<bool>('enable') case final bool isEnabled)
          return isEnabled;
      }catch(_){
        // The settings below, then.
      }
    }
    await Geolocator.openLocationSettings();
    return false;
  }
}
