import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../domain/entities/rider_entity.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';

final class const ProfileRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final ProfileRemoteDatasource _remoteDatasource
}) implements ProfileRepository{

  @override
  Future<Either<Failure, RiderEntity>> getProfile()
  => _requestGuard<RiderEntity>(_remoteDatasource.getProfile);
}
