import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:white_label_delivery/core/entities/date_range_entity.dart';
import 'package:white_label_delivery/core/enums/statement_period.dart';
import 'package:white_label_delivery/core/errors/failures.dart';
import 'package:white_label_delivery/features/reports/domain/entities/account_statement_entity.dart';
import 'package:white_label_delivery/features/reports/domain/repositories/reports_repository.dart';
import 'package:white_label_delivery/features/reports/domain/usecases/get_account_statement_usecase.dart';
import 'package:white_label_delivery/features/reports/presentation/viewmodels/account_statement_viewmodel/account_statement_cubit.dart';
import 'package:white_label_delivery/features/reports/presentation/viewmodels/account_statement_viewmodel/account_statement_state.dart';

AccountStatementEntity _statement(double collected) => AccountStatementEntity(
  orders: const [],
  collections: const [],
  settlements: const [],
  collectedAmount: collected,
  settledAmount: 0.0,
  deliveryFees: 0.0,
  balance: collected
);

/// Records the requested ranges, and answers each with what [onGet] returns.
final class _FakeReportsRepository implements ReportsRepository{
  final List<DateRangeEntity> requests = <DateRangeEntity>[];
  FutureOr<Either<Failure, AccountStatementEntity>> Function(DateRangeEntity range) onGet;

  _FakeReportsRepository(this.onGet);

  @override
  Future<Either<Failure, AccountStatementEntity>> getAccountStatement(DateRangeEntity range) async{
    requests.add(range);
    return onGet(range);
  }
}

void main(){
  final DateTime now = DateTime(2026, 12, 6, 15, 30);

  AccountStatementCubit cubit(_FakeReportsRepository repository, {StatementPeriod period = StatementPeriod.today})
  => AccountStatementCubit(GetAccountStatementUsecase(repository), period: period, now: () => now);

  test("loads the period's days, then the newly chosen ones", () async{
    final _FakeReportsRepository repository = _FakeReportsRepository(
      (DateRangeEntity _) => Right(_statement(100.0))
    );
    final AccountStatementCubit statementCubit = cubit(repository);

    await statementCubit.init();
    expect(statementCubit.state, isA<AccountStatementGetSuccessState>());
    expect(repository.requests.last.from, DateTime(2026, 12, 6));

    await statementCubit.changePeriod(StatementPeriod.last7Days);
    expect(repository.requests.last.from, DateTime(2026, 11, 30));
    expect(repository.requests.last.to, now);

    await statementCubit.changeCustomDays(DateRangeEntity(from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 3)));
    expect(repository.requests.last.from, DateTime(2026, 11));
    expect(repository.requests.last.to, DateTime(2026, 11, 4).subtract(const Duration(milliseconds: 1)));
    expect((statementCubit.state as AccountStatementGetSuccessState).range.daysCount, 3);

    // The same custom days are kept on refresh.
    await statementCubit.refresh();
    expect(repository.requests.last.from, DateTime(2026, 11));
    await statementCubit.close();
  });

  test("keeps the shown statement when refreshing it fails", () async{
    bool isOffline = false;
    final _FakeReportsRepository repository = _FakeReportsRepository(
      (DateRangeEntity _) => isOffline ? const Left(OfflineFailure()) : Right(_statement(100.0))
    );
    final AccountStatementCubit statementCubit = cubit(repository);

    await statementCubit.init();
    isOffline = true;
    await statementCubit.refresh();

    final AccountStatementGetSuccessState state = statementCubit.state as AccountStatementGetSuccessState;
    expect(state.statement.collectedAmount, 100.0);
    expect(state.refreshFailure, isA<OfflineFailure>());
    await statementCubit.close();
  });

  test("shows the failure when there's no statement to keep", () async{
    final AccountStatementCubit statementCubit = cubit(
      _FakeReportsRepository((DateRangeEntity _) => const Left(ServerFailure("Invalid range.")))
    );

    await statementCubit.init();
    expect(statementCubit.state, isA<AccountStatementGetFailureState>());
    await statementCubit.close();
  });

  test("drops the answer of a period the rider already left", () async{
    final Completer<Either<Failure, AccountStatementEntity>> slowToday = Completer<Either<Failure, AccountStatementEntity>>();
    final _FakeReportsRepository repository = _FakeReportsRepository(
      (DateRangeEntity range) => range.daysCount == 1 ? slowToday.future : Right(_statement(700.0))
    );
    final AccountStatementCubit statementCubit = cubit(repository);

    final Future<void> today = statementCubit.init();
    await statementCubit.changePeriod(StatementPeriod.last7Days);
    slowToday.complete(Right(_statement(100.0)));
    await today;

    expect((statementCubit.state as AccountStatementGetSuccessState).statement.collectedAmount, 700.0);
    await statementCubit.close();
  });
}
