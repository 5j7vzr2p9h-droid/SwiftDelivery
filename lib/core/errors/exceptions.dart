final class const OfflineException() implements Exception;

final class const ServerException(
  final String? message,
  {
    /// The error code sent by the server, to react to specific errors.
    final String? code
  }
) implements Exception;

final class const UnknownException() implements Exception;
