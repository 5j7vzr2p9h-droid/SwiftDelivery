import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';

final class const AuthRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final AuthRemoteDatasource _remoteDatasource,
  required final AuthLocalDatasource _localDatasource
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
      return const Right(unit);
    }catch(_){
      return const Left(UnknownFailure());
    }
  }
}
