import 'package:dartz/dartz.dart';

import '../../../../core/entities/device_position_entity.dart';
import '../../../../core/errors/failures.dart';
import '../repositories/tracking_repository.dart';

final class const SendRiderLocationUsecase(final TrackingRepository _repository) {

  Future<Either<Failure, Unit>> call(DevicePositionEntity position) => _repository.sendLocation(position);
}
