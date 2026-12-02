import 'package:dartz/dartz.dart';

import '../../../../core/errors/failures.dart';
import '../repositories/auth_repository.dart';

final class const LoginUsecase(final AuthRepository _repository) {

  Future<Either<Failure, Unit>> call({
    required String username,
    required String password,
    required bool rememberMe
  }) => _repository.login(username: username, password: password, rememberMe: rememberMe);
}
