import '../../../../../core/errors/failures.dart';

sealed class const LoginState();

final class const LoginInitialState() extends LoginState;

final class const LoginLoadingState() extends LoginState;

final class const LoginFailureState(final Failure failure) extends LoginState;

final class const LoginSuccessState() extends LoginState;
