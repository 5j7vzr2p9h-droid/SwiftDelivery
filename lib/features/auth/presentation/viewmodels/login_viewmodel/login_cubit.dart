import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/errors/failures.dart';
import '../../../domain/usecases/login_usecase.dart';
import 'login_state.dart';

final class LoginCubit extends Cubit<LoginState>{
  final LoginUsecase _loginUsecase;

  LoginCubit(this._loginUsecase): super(const LoginInitialState());

  Future<void> login({
    required String username,
    required String password,
    required bool rememberMe
  }) async{
    emit(const LoginLoadingState());
    final Either<Failure, Unit> result = await _loginUsecase(
      username: username,
      password: password,
      rememberMe: rememberMe
    );

    if(isClosed) return;

    result.fold<void>(
      (Failure failure) => emit(LoginFailureState(failure)),
      (Unit _) => emit(const LoginSuccessState())
    );
  }
}
