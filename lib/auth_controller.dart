import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/errors/failures.dart';
import 'features/auth/domain/usecases/logout_usecase.dart';

/// The rider's session, ended on logout or when the server rejects the token.
final class AuthCubit extends Cubit<AuthState>{
  final LogoutUsecase _logoutUsecase;

  AuthCubit(this._logoutUsecase): super(const AuthInitialState());

  /// True from the moment the session is ended until the next login, so the requests
  /// that fail meanwhile with an expired session don't end it again.
  bool get isSessionEnded => state is UnauthenticateLoadingState || state is UnauthenticateSuccessState;

  /// Called on login, so [isSessionEnded] stops reporting the previous logout.
  void authenticated(){
    if(!isClosed)
      emit(const AuthInitialState());
  }

  Future<void> unauthenticate() async{
    if(isClosed || isSessionEnded)
      return;

    emit(const UnauthenticateLoadingState());

    Either<Failure, Unit> result;
    try{
      result = await _logoutUsecase();
    }catch(_){
      result = const Left(UnknownFailure());
    }

    if(isClosed)
      return;

    result.fold<void>(
      (Failure failure) => emit(UnauthenticateFailureState(failure)),
      (Unit _) => emit(const UnauthenticateSuccessState())
    );
  }
}

sealed class const AuthState();

final class const AuthInitialState() extends AuthState;

final class const UnauthenticateLoadingState() extends AuthState;

final class const UnauthenticateFailureState(final Failure failure) extends AuthState;

final class const UnauthenticateSuccessState() extends AuthState;
