import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../../../core/services/push_notifications_service.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

final class const AuthRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final AuthRemoteDatasource _remoteDatasource,
  required final AuthLocalDatasource _localDatasource,
  required final PushNotificationsService _pushNotificationsService
}) implements AuthRepository{

  @override
  Future<Either<Failure, Unit>> login({
    required String username,
    required String password,
    required bool rememberMe
  }) => _requestGuard<Unit>(() async{
    final String accessToken = await _remoteDatasource.login(username: username, password: password);
    // Otherwise the token lives only in the requests' headers, until the app is closed.
    return rememberMe
      ? _localDatasource.saveAccessToken(accessToken)
      : _localDatasource.clear();
  });

  @override
  Future<Either<Failure, Unit>> logout() async{
    try{
      await _remoteDatasource.logout();
      await _localDatasource.clear();
      // So the device stops getting the rider's notifications, whoever logs in next.
      await _pushNotificationsService.unregister();
      return const Right(unit);
    }catch(_){
      return const Left(UnknownFailure());
    }
  }
}
