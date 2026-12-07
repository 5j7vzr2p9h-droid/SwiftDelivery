import 'package:flutter/material.dart';

import '../../../../config/brand/app_brand.dart';
import '../../../../config/routing/routes.dart';
import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/services/external_launcher.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../di.dart';

/// The account's other pages, and the way to reach the support.
final class const AccountMenu({super.key}) extends StatelessWidget {

  Future<void> _emailSupport(BuildContext context) async{
    final bool isOpened = await getIt<ExternalLauncher>().email(AppBrand.supportEmail);
    if(!isOpened && context.mounted)
      SnackBarMessage.showErrorMessage(context, context.l10n.couldNotOpenLink);
  }

  @override
  AppCard build(BuildContext context)
  => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        _MenuTile(
          icon: Icons.privacy_tip_outlined,
          title: context.l10n.privacyPolicy,
          onTap: () => Navigator.pushNamed<void>(context, Routes.privacyPolicy)
        ),
        const Divider(),
        _MenuTile(
          icon: Icons.support_agent_rounded,
          title: context.l10n.contactSupport,
          onTap: () => _emailSupport(context)
        )
      ]
    )
  );
}

final class const _MenuTile({
  required final IconData _icon,
  required final String _title,
  required final VoidCallback _onTap
}) extends StatelessWidget {

  @override
  InkWell build(BuildContext context)
  => InkWell(
    onTap: _onTap,
    child: Padding(
      padding: const EdgeInsets.all(defaultItemsSeparator),
      child: Row(
        spacing: 12.0,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.of(context).mutedContainer,
              borderRadius: const BorderRadius.all(Radius.circular(12.0))
            ),
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Icon(_icon, color: AppColors.of(context).subtitle)
            )
          ),
          Expanded(child: Text(_title, style: TextStyles.font16Weight700)),
          // Flipped in Arabic, to point the way the page opens.
          Icon(Icons.chevron_right_rounded, color: AppColors.of(context).subtitle)
        ]
      )
    )
  );
}
