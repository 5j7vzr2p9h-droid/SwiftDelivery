import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/entities/date_range_entity.dart';
import '../../../../core/enums/statement_period.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/date_formatter.dart';
import '../../../../core/extensions/failure_message.dart';
import '../../../../core/extensions/safe_bottom_padding.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/failure_place_holder.dart';
import '../../../../di.dart';
import '../../../orders/presentation/widgets/orders_change_listener.dart';
import '../../domain/entities/account_statement_entity.dart';
import '../viewmodels/account_statement_viewmodel/account_statement_cubit.dart';
import '../viewmodels/account_statement_viewmodel/account_statement_state.dart';
import '../widgets/statement_period_bar.dart';
import '../widgets/statement_records_sliver.dart';
import '../widgets/statement_sections_bar.dart';
import '../widgets/statement_summary.dart';

/// The rider's account statement: their orders, the cash they collected and what they settled, for a period.
final class const ReportsTab({
  super.key,
  /// Opens the order's details, then refreshes what depends on the orders.
  required final ValueChanged<int> _onOrderTap
}) extends StatelessWidget {

  // Provided here, not with the main page's cubits, because the home tab has its own statement, for today.
  @override
  BlocProvider<AccountStatementCubit> build(BuildContext context)
  => BlocProvider<AccountStatementCubit>(
    create: (BuildContext _) => getIt<AccountStatementCubit>(param1: _initialPeriod)..init(),
    child: _ReportsView(_onOrderTap)
  );
}

const StatementPeriod _initialPeriod = StatementPeriod.last7Days;

final class const _ReportsView(final ValueChanged<int> onOrderTap) extends StatefulWidget {

  @override
  State<_ReportsView> createState() => _ReportsViewState();
}

final class _ReportsViewState extends State<_ReportsView> {
  final ValueNotifier<StatementPeriod> _period = ValueNotifier<StatementPeriod>(_initialPeriod);
  final ValueNotifier<StatementSection> _section = ValueNotifier<StatementSection>(StatementSection.orders);

  @override
  void dispose(){
    _period.dispose();
    _section.dispose();
    super.dispose();
  }

  void _onPeriodSelected(StatementPeriod period){
    _period.value = period;
    context.read<AccountStatementCubit>().changePeriod(period);
  }

  /// Keeps the shown period when the rider cancels, or picks more days than the backend allows.
  Future<void> _pickCustomDays() async{
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateRangeEntity? shownRange = switch(context.read<AccountStatementCubit>().state){
      AccountStatementGetSuccessState(:final DateRangeEntity range) => range,
      AccountStatementLoadingState(:final DateRangeEntity range) => range,
      _ => null
    };
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(today.year - 1, today.month, today.day),
      lastDate: today,
      initialDateRange: shownRange == null
        ? null
        : DateTimeRange(start: DateUtils.dateOnly(shownRange.from), end: DateUtils.dateOnly(shownRange.to))
    );
    if(picked == null || !mounted)
      return;

    final DateRangeEntity days = DateRangeEntity(from: picked.start, to: picked.end);
    if(days.daysCount > StatementPeriod.maxDays){
      SnackBarMessage.showErrorMessage(context, context.l10n.statementRangeTooLong(StatementPeriod.maxDays));
      return;
    }
    _period.value = StatementPeriod.custom;
    context.read<AccountStatementCubit>().changeCustomDays(days);
  }

  @override
  OrdersChangeListener build(BuildContext context)
  => OrdersChangeListener(
    onOrdersChanged: context.read<AccountStatementCubit>().refresh,
    child: Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.reports),
        actions: <Widget>[
          ValueListenableBuilder<StatementPeriod>(
            valueListenable: _period,
            builder: (BuildContext context, StatementPeriod period, Widget? _)
            => IconButton(
              tooltip: context.l10n.periodCustom,
              isSelected: period == StatementPeriod.custom,
              onPressed: _pickCustomDays,
              icon: const Icon(Icons.edit_calendar_outlined),
              selectedIcon: Icon(Icons.edit_calendar_rounded, color: Theme.of(context).colorScheme.primary)
            )
          )
        ]
      ),
      body: RefreshIndicator(
        onRefresh: context.read<AccountStatementCubit>().refresh,
        child: CustomScrollView(
          // So it can always be pulled to refresh, even when the statement doesn't fill it.
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: <Widget>[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(pageContentPadding, 8.0, pageContentPadding, 0.0),
              sliver: SliverToBoxAdapter(
                child: StatementPeriodBar(periodController: _period, onSelected: _onPeriodSelected)
              )
            ),
            SliverPadding(
              padding: const EdgeInsets.all(pageContentPadding).withSafeBottom(context),
              sliver: BlocConsumer<AccountStatementCubit, AccountStatementState>(
                listenWhen: (AccountStatementState previous, AccountStatementState current)
                  => current is AccountStatementGetSuccessState && current.refreshFailure != null,
                listener: (BuildContext context, AccountStatementState state){
                  if(state case AccountStatementGetSuccessState(:final Failure refreshFailure))
                    SnackBarMessage.showErrorMessage(context, refreshFailure.mapFailureToMessage(context));
                },
                builder: (BuildContext context, AccountStatementState state)
                => switch(state){
                  AccountStatementInitialState() => const SliverToBoxAdapter(),
                  AccountStatementLoadingState(:final DateRangeEntity range) => SliverMainAxisGroup(
                    slivers: <Widget>[
                      SliverToBoxAdapter(child: _RangeCaption(range)),
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(child: CircularProgressIndicator())
                      )
                    ]
                  ),
                  AccountStatementGetFailureState(:final Failure failure) => SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: FailurePlaceHolder(
                        failure: failure,
                        onRetry: context.read<AccountStatementCubit>().init
                      )
                    )
                  ),
                  AccountStatementGetSuccessState(
                    :final AccountStatementEntity statement,
                    :final DateRangeEntity range
                  ) => SliverMainAxisGroup(
                    slivers: <Widget>[
                      SliverToBoxAdapter(child: _RangeCaption(range)),
                      SliverToBoxAdapter(child: StatementSummary(statement)),
                      SliverPadding(
                        padding: const EdgeInsets.only(top: 24.0, bottom: defaultItemsSeparator),
                        sliver: SliverToBoxAdapter(
                          child: StatementSectionsBar(sectionController: _section, statement: statement)
                        )
                      ),
                      ValueListenableBuilder<StatementSection>(
                        valueListenable: _section,
                        builder: (BuildContext context, StatementSection section, Widget? _)
                        => StatementRecordsSliver(statement: statement, section: section, onOrderTap: widget.onOrderTap)
                      )
                    ]
                  )
                }
              )
            )
          ]
        )
      )
    )
  );
}

/// Which days the statement is for, e.g. 30 نوفمبر 2026 - 6 ديسمبر 2026.
final class const _RangeCaption(final DateRangeEntity _range) extends StatelessWidget {

  @override
  Padding build(BuildContext context){
    final String locale = context.l10n.localeName;
    final String from = _range.from.formattedDate(locale), to = _range.to.formattedDate(locale);
    return Padding(
      padding: const EdgeInsets.only(bottom: defaultItemsSeparator),
      child: Row(
        spacing: 6.0,
        children: <Widget>[
          Icon(Icons.calendar_today_rounded, size: 16.0, color: AppColors.of(context).subtitle),
          Flexible(
            child: Text(
              from == to ? from : context.l10n.dateRange(from, to),
              style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
            )
          )
        ]
      )
    );
  }
}
