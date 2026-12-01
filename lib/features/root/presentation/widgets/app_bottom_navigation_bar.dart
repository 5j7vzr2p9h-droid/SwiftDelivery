import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/app_icons.dart';
import '../../../../core/utils/text_styles.dart';

enum MainTab { home, orders, reports, account }

final class const AppBottomNavigationBar(
  final ValueNotifier<MainTab> _tabController,
  {super.key}
) extends StatelessWidget {

  @override
  DecoratedBox build(BuildContext context)
  => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outline))
    ),
    child: SafeArea(
      top: false,
      child: ValueListenableBuilder<MainTab>(
        valueListenable: _tabController,
        builder: (BuildContext context, MainTab selectedTab, Widget? _)
        => Row(
          children: <Widget>[
            for(final MainTab tab in MainTab.values)
              Expanded(
                child: _NavigationItem(
                  icon: switch(tab){
                    .home => Icons.home_outlined,
                    .orders => AppIcons.box,
                    .reports => Icons.bar_chart_rounded,
                    .account => Icons.person_outline_rounded
                  },
                  label: switch(tab){
                    .home => context.l10n.home,
                    .orders => context.l10n.orders,
                    .reports => context.l10n.reports,
                    .account => context.l10n.account
                  },
                  isSelected: tab == selectedTab,
                  onTap: () => _tabController.value = tab
                )
              )
          ]
        )
      )
    )
  );
}

final class const _NavigationItem({
  required final IconData _icon,
  required final String _label,
  required final bool _isSelected,
  required final VoidCallback _onTap
}) extends StatelessWidget {

  @override
  InkWell build(BuildContext context){
    final Color color = _isSelected
      ? Theme.of(context).colorScheme.primary
      : AppColors.of(context).subtitle!;
    return InkWell(
      onTap: _onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10.0),
        child: Column(
          mainAxisSize: .min,
          spacing: 4.0,
          children: <Widget>[
            Icon(_icon, color: color, size: 26.0),
            Text(
              _label,
              style: (_isSelected ? TextStyles.font12Weight700 : TextStyles.font12Weight400)
                .copyWith(color: color)
            )
          ]
        )
      )
    );
  }
}
