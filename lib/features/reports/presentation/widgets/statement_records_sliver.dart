import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../domain/entities/account_statement_entity.dart';
import '../../domain/entities/statement_order_entity.dart';
import 'statement_order_tile.dart';
import 'statement_sections_bar.dart';
import 'statement_transaction_tile.dart';

/// The [_section]'s rows of the statement, as a sliver of the reports tab's scroll view.
final class const StatementRecordsSliver({
  super.key,
  required final AccountStatementEntity _statement,
  required final StatementSection _section,
  required final ValueChanged<int> _onOrderTap
}) extends StatelessWidget {

  @override
  Widget build(BuildContext context){
    final int count = switch(_section){
      .orders => _statement.orders.length,
      .collections => _statement.collections.length,
      .settlements => _statement.settlements.length
    };
    if(count == 0)
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 32.0),
          child: Text(
            context.l10n.noStatementRecords,
            textAlign: .center,
            style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
          )
        )
      );
    return SliverList.separated(
      itemCount: count,
      separatorBuilder: (BuildContext context, int _) => const SizedBox(height: defaultItemsSeparator),
      itemBuilder: (BuildContext context, int index) => switch(_section){
        .orders => _orderTile(_statement.orders[index]),
        .collections => StatementTransactionTile(_statement.collections[index], isSettlement: false),
        .settlements => StatementTransactionTile(_statement.settlements[index], isSettlement: true)
      }
    );
  }

  StatementOrderTile _orderTile(StatementOrderEntity order)
  => StatementOrderTile(
    order,
    onTap: order.id == null ? null : () => _onOrderTap(order.id!)
  );
}
