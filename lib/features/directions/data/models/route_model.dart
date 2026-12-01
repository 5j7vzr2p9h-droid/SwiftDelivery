import '../../../../core/entities/geo_point_entity.dart';
import '../../domain/entities/route_entity.dart';

/// A route of Google's Routes API.
final class const RouteModel({
  required super.points,
  required super.distanceInMeters,
  required super.durationInSeconds
}) extends RouteEntity{

  /// Null when the route has no path, so there's nothing to follow.
  static RouteModel? fromJson(dynamic json){
    final String? encodedPolyline = json["polyline"]?["encodedPolyline"];
    if(encodedPolyline == null || encodedPolyline.isEmpty)
      return null;

    return RouteModel(
      points: _decodePolyline(encodedPolyline),
      // Left out by Google when zero, i.e. the rider is already there.
      distanceInMeters: ((json["distanceMeters"] as num?) ?? 0).toDouble(),
      // e.g. "754s".
      durationInSeconds: double.tryParse("${json["duration"] ?? "0s"}".replaceAll("s", ""))?.round() ?? 0
    );
  }
}

/// Google's encoded polyline format, see https://developers.google.com/maps/documentation/utilities/polylinealgorithm
List<GeoPointEntity> _decodePolyline(String encoded){
  final List<GeoPointEntity> points = <GeoPointEntity>[];
  int index = 0, latitude = 0, longitude = 0;

  // A signed number split in 5 bits chunks, each one with a flag telling whether another one follows.
  int readNumber(){
    int result = 0, shift = 0, chunk;
    do{
      chunk = encoded.codeUnitAt(index++) - 63;
      result |= (chunk & 0x1F) << shift;
      shift += 5;
    }while(chunk >= 0x20);
    return (result & 1) == 1 ? ~(result >> 1) : result >> 1;
  }

  while(index < encoded.length){
    // Each point is stored as its difference from the previous one.
    latitude += readNumber();
    longitude += readNumber();
    points.add(GeoPointEntity(latitude: latitude / 1e5, longitude: longitude / 1e5));
  }
  return points;
}
