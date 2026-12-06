import 'package:dartz/dartz.dart';

import '../../../../core/entities/date_range_entity.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/network/request_guard.dart';
import '../../domain/entities/account_statement_entity.dart';
import '../../domain/repositories/reports_repository.dart';
import '../datasources/reports_remote_datasource.dart';

final class const ReportsRepositoryImpl({
  required final RequestGuard _requestGuard,
  required final ReportsRemoteDatasource _remoteDatasource
}) implements ReportsRepository{

  @override
  Future<Either<Failure, AccountStatementEntity>> getAccountStatement(DateRangeEntity range)
  => _requestGuard<AccountStatementEntity>(() => _remoteDatasource.getAccountStatement(range));
}
