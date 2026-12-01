import 'package:dartz/dartz.dart';

import '../../../../core/entities/device_position_entity.dart';
import '../../../../core/errors/failures.dart';

abstract interface class TrackingRepository {
  /// Lets the dispatch see where the rider is.
  Future<Either<Failure, Unit>> sendLocation(DevicePositionEntity position);
}
