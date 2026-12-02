import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';

abstract interface class AuthRepository {
  /// The session is kept after the app is closed only when [rememberMe] is set.
  Future<Either<Failure, Unit>> login({
    required String username,
    required String password,
    required bool rememberMe
  });
  Future<Either<Failure, Unit>> logout();
}
