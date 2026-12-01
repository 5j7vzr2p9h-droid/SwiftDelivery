import '../../../../core/entities/geo_point_entity.dart';

/// The way from the rider to the customer, as Google found it.
class const RouteEntity({
  /// From the rider to the customer, never empty.
  required final List<GeoPointEntity> points,
  required final double distanceInMeters,
  required final int durationInSeconds
});
