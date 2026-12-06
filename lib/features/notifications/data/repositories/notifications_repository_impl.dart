
import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../domain/repositories/notifications_repository.dart';
import '../datasources/notifications_remote_datasource.dart';

final class const NotificationsRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final NotificationsRemoteDatasource _remoteDatasource
}) implements NotificationsRepository{

  @override
  Future<Either<Failure, Unit>> registerDevice(String fid)
  => _requestGuard<Unit>(() => _remoteDatasource.registerDevice(fid));
}
