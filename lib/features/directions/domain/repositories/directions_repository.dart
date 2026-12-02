import 'package:dartz/dartz.dart';

import '../../../../core/entities/geo_point_entity.dart';
import '../../../../core/errors/failures.dart';
import '../../../orders/domain/entities/delivery_address_entity.dart';
import '../entities/route_entity.dart';

abstract interface class DirectionsRepository {
  /// Fails with [ErrorCodes.routeNotFound] when there's no way to the [destination].
  Future<Either<Failure, RouteEntity>> getRoute({
    required GeoPointEntity origin,
    required DeliveryAddressEntity destination
  });
}
