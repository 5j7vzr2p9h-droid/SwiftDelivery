import 'package:dartz/dartz.dart';

import '../../../../core/entities/date_range_entity.dart';
import '../../../../core/errors/failures.dart';
import '../entities/account_statement_entity.dart';
import '../repositories/reports_repository.dart';

final class const GetAccountStatementUsecase(final ReportsRepository _repository) {

  Future<Either<Failure, AccountStatementEntity>> call(DateRangeEntity range)
  => _repository.getAccountStatement(range);
}
