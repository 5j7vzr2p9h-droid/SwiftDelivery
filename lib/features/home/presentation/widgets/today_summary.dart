import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/widgets/figure_tile.dart';
import '../../../../core/widgets/inline_failure.dart';
import '../../../reports/domain/entities/account_statement_entity.dart';
import '../../../reports/presentation/viewmodels/account_statement_viewmodel/account_statement_cubit.dart';
import '../../../reports/presentation/viewmodels/account_statement_viewmodel/account_statement_state.dart';

/// What the rider did today, from today's account statement.
final class const TodaySummary({super.key}) extends StatelessWidget {

  @override
  BlocBuilder<AccountStatementCubit, AccountStatementState> build(BuildContext context)
  => BlocBuilder<AccountStatementCubit, AccountStatementState>(
    builder: (BuildContext context, AccountStatementState state){
      if(state case AccountStatementGetFailureState(:final Failure failure))
        return InlineFailure(failure: failure, onRetry: context.read<AccountStatementCubit>().init);

      // Dashes until it's loaded, the tiles keep their place meanwhile.
      final AccountStatementEntity? statement = switch(state){
        AccountStatementGetSuccessState(:final AccountStatementEntity statement) => statement,
        _ => null
      };
      String? amount(double? value) => value == null ? null : context.l10n.amountWithCurrency(value.formatted);
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: .stretch,
          spacing: defaultItemsSeparator,
          children: <Widget>[
            Expanded(
              child: FigureTile(
                icon: AppIcons.clipboardCheck,
                iconColor: AppColors.of(context).success!,
                value: statement?.deliveredCount.toString(),
                label: context.l10n.delivered
              )
            ),
            Expanded(
              child: FigureTile(
                icon: AppIcons.moneyBillWave,
                iconColor: AppColors.of(context).success!,
                value: amount(statement?.collectedAmount),
                label: context.l10n.collectedTotal
              )
            ),
            Expanded(
              child: FigureTile(
                icon: AppIcons.wallet,
                iconColor: Theme.of(context).colorScheme.primary,
                value: amount(statement?.balance),
                label: context.l10n.balanceToSettle
              )
            )
          ]
        )
      );
    }
  );
}
