import 'geo_point_entity.dart';

/// Where the rider's device is, as reported by its location service.
class const DevicePositionEntity({
  required final GeoPointEntity point,
  /// Degrees clockwise from the north, null when standing still, where the device can't tell.
  required final double? heading,
  /// In meters per second.
  required final double speed,
  /// The radius in meters the real position is likely within.
  required final double accuracy,
  required final DateTime timestamp
});
