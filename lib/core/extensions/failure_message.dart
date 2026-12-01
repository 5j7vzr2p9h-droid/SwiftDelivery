import 'package:flutter/widgets.dart';

import '../errors/error_codes.dart';
import '../errors/failures.dart';
import 'context_l10n.dart';

extension FailureMessage on Failure{
  String mapFailureToMessage(BuildContext context)
  => switch(this){
    ServerFailure(code: ErrorCodes.routeNotFound) => context.l10n.routeNotFound,
    ServerFailure(:final String? message) when message != null && message.isNotEmpty => message,
    OfflineFailure() => context.l10n.noInternetMessage,
    ServerFailure() || UnknownFailure() => context.l10n.unknownError
  };
}
