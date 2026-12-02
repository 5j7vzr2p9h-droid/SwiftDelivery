import 'package:dartz/dartz.dart';

import '../../../../core/entities/geo_point_entity.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../../orders/domain/entities/delivery_address_entity.dart';
import '../../domain/entities/route_entity.dart';
import '../../domain/repositories/directions_repository.dart';
import '../datasources/directions_remote_datasource.dart';

final class const DirectionsRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final DirectionsRemoteDatasource _remoteDatasource
}) implements DirectionsRepository{

  @override
  Future<Either<Failure, RouteEntity>> getRoute({
    required GeoPointEntity origin,
    required DeliveryAddressEntity destination
  }) => _requestGuard<RouteEntity>(
    () => _remoteDatasource.getRoute(origin: origin, destination: destination)
  );
}
