import 'package:flutter/material.dart';

import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/widgets/app_filter_chip.dart';
import '../../domain/entities/account_statement_entity.dart';

/// The statement's rows that are listed.
enum StatementSection { orders, collections, settlements }

final class const StatementSectionsBar({
  super.key,
  required final ValueNotifier<StatementSection> _sectionController,
  required final AccountStatementEntity _statement
}) extends StatelessWidget {

  @override
  ValueListenableBuilder<StatementSection> build(BuildContext context)
  => ValueListenableBuilder<StatementSection>(
    valueListenable: _sectionController,
    builder: (BuildContext context, StatementSection selectedSection, Widget? _)
    => SingleChildScrollView(
      scrollDirection: .horizontal,
      child: Row(
        spacing: 8.0,
        children: <Widget>[
          for(final StatementSection section in StatementSection.values)
            AppFilterChip(
              label: switch(section){
                .orders => context.l10n.filterWithCount(context.l10n.orders, _statement.orders.length),
                .collections => context.l10n.filterWithCount(
                  context.l10n.collections,
                  _statement.collections.length
                ),
                .settlements => context.l10n.filterWithCount(
                  context.l10n.settlements,
                  _statement.settlements.length
                )
              },
              isSelected: section == selectedSection,
              onTap: () => _sectionController.value = section
            )
        ]
      )
    )
  );
}
