import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/rider_entity.dart';

abstract interface class ProfileRepository {
  Future<Either<Failure, RiderEntity>> getProfile();
}
