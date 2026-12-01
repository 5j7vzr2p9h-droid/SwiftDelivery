sealed class const Failure();

final class const OfflineFailure() extends Failure;

final class const ServerFailure(
  final String? message,
  {
    /// The error code sent by the server, to react to specific errors.
    final String? code
  }
) extends Failure;

final class const UnknownFailure() extends Failure;
