import 'dart:async';

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:geolocator/geolocator.dart';

import '../entities/device_position_entity.dart';
import '../entities/geo_point_entity.dart';
import '../enums/location_access.dart';

/// The device's location, shared by everything that follows the rider.
abstract interface class LocationService {
  /// Asks for the permission unless it was already given, or refused for good.
  Future<LocationAccess> requestAccess();

  /// Like [requestAccess] without asking, e.g. to tell why [positions] failed.
  Future<LocationAccess> checkAccess();

  /// One stream for every listener, the device is followed while at least one listens.
  /// Listen to it once [requestAccess] is granted.
  Stream<DevicePositionEntity> get positions;

  /// The latest of the [positions], null before the first one.
  DevicePositionEntity? get lastPosition;

  /// Opens where the missing [access] can be given: the location settings, or the app's.
  Future<bool> openSettings(LocationAccess access);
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

  Stream<DevicePositionEntity>? _positions;
  DevicePositionEntity? _lastPosition;
  // Asking twice at once throws, which happens when the tracking and the directions page start together.
  Future<LocationAccess>? _pendingRequest;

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
    .android => AndroidSettings(
      accuracy: .high,
      distanceFilter: _distanceFilterInMeters,
      intervalDuration: const Duration(seconds: 3),
      // A foreground service, so the rider is still followed while calling the customer or with the screen off.
      foregroundNotificationConfig: ForegroundNotificationConfig(
        notificationTitle: _notificationTitle,
        notificationText: _notificationText,
        notificationChannelName: _notificationTitle,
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
  Future<bool> openSettings(LocationAccess access)
  => access == .serviceDisabled ? Geolocator.openLocationSettings() : Geolocator.openAppSettings();
}
