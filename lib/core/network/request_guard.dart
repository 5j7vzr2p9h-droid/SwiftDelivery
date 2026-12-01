import 'package:dartz/dartz.dart';

import '../errors/exceptions.dart';
import '../errors/failures.dart';
import '../services/network_info.dart';

/// Runs the repositories' remote requests, checking the connection first
/// and mapping the datasources' exceptions to failures, so each repository doesn't repeat it.
abstract interface class RequestGuard {
  Future<Either<Failure, T>> call<T>(Future<T> Function() request);
}

final class const RequestGuardImpl(final NetworkInfo _networkInfo) implements RequestGuard{

  @override
  Future<Either<Failure, T>> call<T>(Future<T> Function() request) async{
    if(!await _networkInfo.isDeviceConnected)
      return const Left(OfflineFailure());
    try{
      return Right(await request());
    }on ServerException catch(exception){
      return Left(ServerFailure(exception.message, code: exception.code));
    }on OfflineException{
      return const Left(OfflineFailure());
    }catch(_){
      return const Left(UnknownFailure());
    }
  }
}
