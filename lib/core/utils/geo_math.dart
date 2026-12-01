import 'dart:math' as math;

import '../entities/geo_point_entity.dart';

/// Where a point falls on a polyline.
typedef PolylineSnap = ({
  /// The nearest point on the polyline.
  GeoPointEntity point,
  /// The segment [point] is on, from the polyline's point at that index to the next one.
  int segmentIndex,
  /// From the original point to [point].
  double distanceInMeters
});

abstract final class GeoMath {
  static const double _earthRadiusInMeters = 6371000.0;

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;

  /// Along the earth's surface (haversine).
  static double distanceInMeters(GeoPointEntity from, GeoPointEntity to){
    final double latitudeDelta = _toRadians(to.latitude - from.latitude),
      longitudeDelta = _toRadians(to.longitude - from.longitude);
    final double a = math.pow(math.sin(latitudeDelta / 2), 2)
      + math.cos(_toRadians(from.latitude)) * math.cos(_toRadians(to.latitude))
      * math.pow(math.sin(longitudeDelta / 2), 2);
    return 2 * _earthRadiusInMeters * math.asin(math.min(1.0, math.sqrt(a)));
  }

  static double lengthInMeters(List<GeoPointEntity> polyline){
    double length = 0.0;
    for(int i = 1; i < polyline.length; i++)
      length += distanceInMeters(polyline[i - 1], polyline[i]);
    return length;
  }

  /// The nearest point to [point] on the [polyline], which has at least one point.
  static PolylineSnap snapToPolyline(GeoPointEntity point, List<GeoPointEntity> polyline){
    if(polyline.length == 1)
      return (point: polyline.first, segmentIndex: 0, distanceInMeters: distanceInMeters(point, polyline.first));

    // Flattened to meters around the point, precise enough at a city's scale and far cheaper than spherical math.
    final double metersPerLatitudeDegree = _toRadians(1.0) * _earthRadiusInMeters;
    final double metersPerLongitudeDegree = metersPerLatitudeDegree * math.cos(_toRadians(point.latitude));
    (double, double) toMeters(GeoPointEntity other) => (
      (other.longitude - point.longitude) * metersPerLongitudeDegree,
      (other.latitude - point.latitude) * metersPerLatitudeDegree
    );

    int nearestSegment = 0;
    double nearestDistance = double.infinity, nearestX = 0.0, nearestY = 0.0;
    for(int i = 0; i < polyline.length - 1; i++){
      final (double startX, double startY) = toMeters(polyline[i]);
      final (double endX, double endY) = toMeters(polyline[i + 1]);
      final double segmentX = endX - startX, segmentY = endY - startY;
      final double squaredLength = segmentX * segmentX + segmentY * segmentY;
      // How far along the segment the point projects, kept within the segment. The point is at (0, 0).
      final double progress = squaredLength == 0.0
        ? 0.0
        : ((-startX * segmentX - startY * segmentY) / squaredLength).clamp(0.0, 1.0);
      final double x = startX + progress * segmentX, y = startY + progress * segmentY;
      final double distance = math.sqrt(x * x + y * y);
      if(distance < nearestDistance){
        nearestSegment = i;
        nearestDistance = distance;
        nearestX = x;
        nearestY = y;
      }
    }

    return (
      point: GeoPointEntity(
        latitude: point.latitude + nearestY / metersPerLatitudeDegree,
        longitude: point.longitude + nearestX / metersPerLongitudeDegree
      ),
      segmentIndex: nearestSegment,
      distanceInMeters: nearestDistance
    );
  }
}
