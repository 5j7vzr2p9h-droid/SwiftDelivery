import 'package:flutter/material.dart';

import '../../../../core/enums/statement_period.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/widgets/app_filter_chip.dart';

/// The ready made periods. The custom one is picked from the app bar, so these fit on the narrow screens.
final class const StatementPeriodBar({
  super.key,
  required final ValueNotifier<StatementPeriod> _periodController,
  required final ValueChanged<StatementPeriod> _onSelected
}) extends StatelessWidget {

  @override
  ValueListenableBuilder<StatementPeriod> build(BuildContext context)
  => ValueListenableBuilder<StatementPeriod>(
    valueListenable: _periodController,
    builder: (BuildContext context, StatementPeriod selectedPeriod, Widget? _)
    => SingleChildScrollView(
      scrollDirection: .horizontal,
      child: Row(
        spacing: 8.0,
        children: <Widget>[
          for(final StatementPeriod period in StatementPeriod.values)
            if(period != .custom)
              AppFilterChip(
                label: switch(period){
                  .today => context.l10n.periodToday,
                  .last7Days => context.l10n.periodLast7Days,
                  .thisMonth => context.l10n.periodThisMonth,
                  .custom => context.l10n.periodCustom
                },
                isSelected: period == selectedPeriod,
                onTap: () => _onSelected(period)
              )
        ]
      )
    )
  );
}
