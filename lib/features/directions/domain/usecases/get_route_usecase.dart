import 'package:dartz/dartz.dart';

import '../../../../core/entities/geo_point_entity.dart';
import '../../../../core/errors/failures.dart';
import '../../../orders/domain/entities/delivery_address_entity.dart';
import '../entities/route_entity.dart';
import '../repositories/directions_repository.dart';

final class const GetRouteUsecase(final DirectionsRepository _repository) {

  Future<Either<Failure, RouteEntity>> call({
    required GeoPointEntity origin,
    required DeliveryAddressEntity destination
  }) => _repository.getRoute(origin: origin, destination: destination);
}
