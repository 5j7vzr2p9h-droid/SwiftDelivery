import 'package:dio/dio.dart';

import '../../../../core/constants/google_maps_config.dart';
import '../../../../core/entities/geo_point_entity.dart';
import '../../../../core/errors/error_codes.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/api_error_handler.dart';
import '../../../../core/utils/app_locales.dart';
import '../../../orders/domain/entities/delivery_address_entity.dart';
import '../models/route_model.dart';

abstract interface class DirectionsRemoteDatasource {
  Future<RouteModel> getRoute({
    required GeoPointEntity origin,
    required DeliveryAddressEntity destination
  });
}

/// Google's Routes API, see https://developers.google.com/maps/documentation/routes/compute_route_directions
final class const DirectionsRemoteDatasourceImpl(final Dio _dio) implements DirectionsRemoteDatasource{

  @override
  Future<RouteModel> getRoute({
    required GeoPointEntity origin,
    required DeliveryAddressEntity destination
  }) async{
    final RouteModel? route = await ApiErrorHandler.guard<RouteModel?>(() async{
      final Response response = await _dio.post(
        GoogleMapsConfig.computeRoutes,
        options: Options(
          // Google bills by the fields asked for, so only what the map shows.
          headers: <String, String>{
            "X-Goog-FieldMask": "routes.distanceMeters,routes.duration,routes.polyline.encodedPolyline"
          }
        ),
        data: <String, dynamic>{
          "origin": _waypoint(origin),
          "destination": switch(destination){
            DeliveryAddressEntity(:final double latitude, :final double longitude)
              => _waypoint(GeoPointEntity(latitude: latitude, longitude: longitude)),
            // The customer didn't pin the location, so Google finds the address.
            _ => <String, dynamic>{"address": destination.description}
          },
          "travelMode": GoogleMapsConfig.travelMode,
          // More points than the default overview, so the line follows the streets' curves.
          "polylineQuality": "HIGH_QUALITY",
          "languageCode": AppLocales.ar,
          "units": "METRIC"
        }
      );
      final List<dynamic>? routes = response.data["routes"];
      return routes == null || routes.isEmpty ? null : RouteModel.fromJson(routes.first);
    });

    // Thrown out of the guard, which would turn it into an unknown failure.
    if(route == null)
      throw const ServerException(null, code: ErrorCodes.routeNotFound);
    return route;
  }

  Map<String, dynamic> _waypoint(GeoPointEntity point)
  => <String, dynamic>{
    "location": <String, dynamic>{
      "latLng": <String, double>{"latitude": point.latitude, "longitude": point.longitude}
    }
  };
}
