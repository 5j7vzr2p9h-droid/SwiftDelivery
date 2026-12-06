import '../../../../../core/entities/date_range_entity.dart';
import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/account_statement_entity.dart';

sealed class const AccountStatementState();

final class const AccountStatementInitialState() extends AccountStatementState;

final class const AccountStatementLoadingState(
  /// What's being loaded, so the period shows meanwhile.
  final DateRangeEntity range
) extends AccountStatementState;

final class const AccountStatementGetSuccessState({
  required final AccountStatementEntity statement,
  /// What [statement] was fetched for.
  required final DateRangeEntity range,
  /// Set when refreshing the shown statement failed, so it's what's still shown.
  final Failure? refreshFailure
}) extends AccountStatementState;

final class const AccountStatementGetFailureState(final Failure failure) extends AccountStatementState;
