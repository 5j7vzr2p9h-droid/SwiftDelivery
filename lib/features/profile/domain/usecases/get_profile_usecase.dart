import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../entities/rider_entity.dart';
import '../repositories/profile_repository.dart';

final class const GetProfileUsecase(final ProfileRepository _repository) {

  Future<Either<Failure, RiderEntity>> call() => _repository.getProfile();
}
