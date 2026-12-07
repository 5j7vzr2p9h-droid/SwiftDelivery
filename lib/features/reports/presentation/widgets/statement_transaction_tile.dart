import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/date_formatter.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/statement_transaction_entity.dart';

/// Cash the rider collected, or handed over when [_isSettlement].
final class const StatementTransactionTile(
  final StatementTransactionEntity _transaction,
  {
    super.key,
    required final bool _isSettlement
  }
) extends StatelessWidget {

  @override
  AppCard build(BuildContext context){
    final Color subtitleColor = AppColors.of(context).subtitle!;
    final Color color = _isSettlement ? Theme.of(context).colorScheme.primary : AppColors.of(context).success!;
    final String title = _isSettlement
      ? context.l10n.settlement
      : _transaction.orderNumber == null
        ? context.l10n.collectedTotal
        : context.l10n.orderWithNumber(_transaction.orderNumber!);
    return AppCard(
      child: Row(
        spacing: 12.0,
        children: <Widget>[
          CircleAvatar(
            radius: 20.0,
            backgroundColor: color.withValues(alpha: 0.12),
            child: Icon(
              _isSettlement ? AppIcons.handHoldingUsd : AppIcons.moneyBillWave,
              size: 20.0,
              color: color
            )
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: .start,
              spacing: 2.0,
              children: <Widget>[
                Text(title, style: TextStyles.font14Weight700),
                if(_transaction.date case final DateTime date)
                  Text(
                    date.formattedDayAndTime(context.l10n.localeName),
                    style: TextStyles.font12Weight400.copyWith(color: subtitleColor)
                  ),
                if(_transaction.note case final String note)
                  Text(note, style: TextStyles.font12Weight400.copyWith(color: subtitleColor))
              ]
            )
          ),
          Text(
            context.l10n.amountWithCurrency(_transaction.amount.formatted),
            style: TextStyles.font14Weight700.copyWith(color: color)
          )
        ]
      )
    );
  }
}
