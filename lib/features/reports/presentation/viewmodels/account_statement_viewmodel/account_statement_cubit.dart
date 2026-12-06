import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/entities/date_range_entity.dart';
import '../../../../../core/enums/statement_period.dart';
import '../../../../../core/errors/failures.dart';
import '../../../domain/entities/account_statement_entity.dart';
import '../../../domain/usecases/get_account_statement_usecase.dart';
import 'account_statement_state.dart';

final class AccountStatementCubit extends Cubit<AccountStatementState>{
  final GetAccountStatementUsecase _getAccountStatementUsecase;
  /// Read on every request, so "today" moves on after midnight. Replaced in the tests.
  final DateTime Function() _now;

  StatementPeriod _period;
  /// The picked days, while the [_period] is [StatementPeriod.custom].
  DateRangeEntity? _customDays;
  /// Increases with every request, so an older response arriving last doesn't overwrite a newer one.
  int _request = 0;

  AccountStatementCubit(
    this._getAccountStatementUsecase,
    {
      required StatementPeriod period,
      this._now = DateTime.now
    }
  ): assert(period != StatementPeriod.custom, "Custom days are given with changeCustomDays"),
    _period = period,
    super(const AccountStatementInitialState());

  /// Loads the statement, also the retry after a failure.
  Future<void> init() => _load(keepShownStatement: false);

  /// Re-fetches the statement keeping the shown one meanwhile, e.g. on pull to refresh, or after an order changed.
  Future<void> refresh() => _load(keepShownStatement: true);

  Future<void> changePeriod(StatementPeriod period) async{
    assert(period != StatementPeriod.custom, "Custom days are given with changeCustomDays");
    if(period == _period)
      return;
    _period = period;
    _customDays = null;
    await _load(keepShownStatement: false);
  }

  /// Shows the days from [days]' first one to its last one, the caller keeps them within [StatementPeriod.maxDays].
  Future<void> changeCustomDays(DateRangeEntity days) async{
    _period = StatementPeriod.custom;
    _customDays = days;
    await _load(keepShownStatement: false);
  }

  DateRangeEntity _range(){
    final DateTime now = _now();
    return _period.rangeAt(now)
      ?? DateRangeEntity.wholeDays(firstDay: _customDays!.from, lastDay: _customDays!.to, now: now);
  }

  Future<void> _load({required bool keepShownStatement}) async{
    final DateRangeEntity range = _range();
    final bool isShowingStatement = keepShownStatement && state is AccountStatementGetSuccessState;
    if(!isShowingStatement)
      emit(AccountStatementLoadingState(range));

    final int request = ++_request;
    final Either<Failure, AccountStatementEntity> result = await _getAccountStatementUsecase(range);

    if(isClosed || request != _request)
      return;

    result.fold<void>(
      (Failure failure){
        if(state case final AccountStatementGetSuccessState current when isShowingStatement)
          emit(AccountStatementGetSuccessState(
            statement: current.statement,
            range: current.range,
            refreshFailure: failure
          ));
        else
          emit(AccountStatementGetFailureState(failure));
      },
      (AccountStatementEntity statement) => emit(AccountStatementGetSuccessState(statement: statement, range: range))
    );
  }
}
