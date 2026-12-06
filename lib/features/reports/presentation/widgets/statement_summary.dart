import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/widgets/figure_tile.dart';
import '../../domain/entities/account_statement_entity.dart';

/// The statement's totals: the orders, then the money.
final class const StatementSummary(final AccountStatementEntity _statement, {super.key}) extends StatelessWidget {

  @override
  Column build(BuildContext context){
    final Color primary = Theme.of(context).colorScheme.primary;
    String amount(double value) => context.l10n.amountWithCurrency(value.formatted);
    return Column(
      spacing: defaultItemsSeparator,
      children: <Widget>[
        _TilesRow(<Widget>[
          FigureTile(
            icon: Icons.list_alt_rounded,
            iconColor: primary,
            value: "${_statement.orders.length}",
            label: context.l10n.totalOrders
          ),
          FigureTile(
            icon: Icons.check_box,
            iconColor: AppColors.of(context).success!,
            value: "${_statement.deliveredCount}",
            label: context.l10n.delivered
          ),
          FigureTile(
            icon: Icons.cancel_outlined,
            iconColor: Theme.of(context).colorScheme.error,
            value: "${_statement.notDeliveredCount}",
            label: context.l10n.notDelivered
          )
        ]),
        _TilesRow(<Widget>[
          FigureTile(
            icon: Icons.payments_outlined,
            iconColor: AppColors.of(context).success!,
            value: amount(_statement.collectedAmount),
            label: context.l10n.collectedTotal
          ),
          FigureTile(
            icon: Icons.account_balance_outlined,
            iconColor: primary,
            value: amount(_statement.settledAmount),
            label: context.l10n.settledTotal
          )
        ]),
        _TilesRow(<Widget>[
          FigureTile(
            icon: Icons.account_balance_wallet_outlined,
            iconColor: primary,
            value: amount(_statement.balance),
            label: context.l10n.balanceToSettle
          ),
          FigureTile(
            icon: Icons.delivery_dining_rounded,
            iconColor: primary,
            value: amount(_statement.deliveryFees),
            label: context.l10n.deliveryFee
          )
        ])
      ]
    );
  }
}

/// Tiles of the same height side by side.
final class const _TilesRow(final List<Widget> _tiles) extends StatelessWidget {

  @override
  IntrinsicHeight build(BuildContext context)
  => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: .stretch,
      spacing: defaultItemsSeparator,
      children: <Widget>[
        for(final Widget tile in _tiles) Expanded(child: tile)
      ]
    )
  );
}
