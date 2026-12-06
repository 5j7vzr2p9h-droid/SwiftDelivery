import 'package:dartz/dartz.dart';

import '../../../../core/entities/date_range_entity.dart';
import '../../../../core/errors/failures.dart';
import '../entities/account_statement_entity.dart';

abstract interface class ReportsRepository {
  Future<Either<Failure, AccountStatementEntity>> getAccountStatement(DateRangeEntity range);
}
