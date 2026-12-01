import 'package:dartz/dartz.dart';

import '../../../../core/entities/device_position_entity.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../domain/repositories/tracking_repository.dart';
import '../datasources/tracking_remote_datasource.dart';
import '../models/rider_location_model.dart';

final class const TrackingRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final TrackingRemoteDatasource _remoteDatasource
}) implements TrackingRepository{

  @override
  Future<Either<Failure, Unit>> sendLocation(DevicePositionEntity position)
  => _requestGuard<Unit>(() => _remoteDatasource.sendLocation(RiderLocationModel.fromEntity(position)));
}
