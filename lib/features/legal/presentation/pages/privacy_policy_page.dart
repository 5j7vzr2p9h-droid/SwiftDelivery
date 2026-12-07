import 'package:flutter/material.dart';

import '../../../../config/brand/app_brand.dart';
import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/extensions/safe_bottom_padding.dart';
import '../../../../core/services/external_launcher.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../di.dart';
import '../content/privacy_policy_content.dart';

/// The app's privacy policy, written in the app rather than loaded, see [PrivacyPolicyContent].
final class const PrivacyPolicyPage({super.key}) extends StatelessWidget {

  @override
  Scaffold build(BuildContext context){
    final PrivacyPolicyContent policy = PrivacyPolicyContent.of(Localizations.localeOf(context).languageCode);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.privacyPolicy)),
      body: ListView(
        padding: const EdgeInsets.all(pageContentPadding).withSafeBottom(context),
        children: <Widget>[
          AppCard(
            padding: const EdgeInsets.all(pageContentPadding),
            child: Column(
              crossAxisAlignment: .start,
              spacing: 8.0,
              children: <Widget>[
                Text(
                  policy.lastUpdated,
                  style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).subtitle)
                ),
                Text(policy.introduction, style: _bodyStyle)
              ]
            )
          ),
          for(final PolicySection section in policy.sections) ...<Widget>[
            const SizedBox(height: defaultItemsSeparator),
            _SectionCard(section)
          ]
        ]
      )
    );
  }
}

/// Long text reads better with more space between the lines.
const TextStyle _bodyStyle = TextStyle(
  fontFamily: AppBrand.fontFamily,
  fontSize: 14.0,
  height: 1.6
);

final class const _SectionCard(final PolicySection _section) extends StatelessWidget {

  @override
  AppCard build(BuildContext context)
  => AppCard(
    padding: const EdgeInsets.all(pageContentPadding),
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: 8.0,
      children: <Widget>[
        Text(_section.title, style: TextStyles.font16Weight700),
        for(final PolicyBlock block in _section.blocks)
          switch(block){
            PolicyParagraph(:final String text) => Text(text, style: _bodyStyle),
            PolicyBullet(:final String text, :final String? label) => _Bullet(text: text, label: label),
            PolicyContactEmail() => const _ContactEmail()
          }
      ]
    )
  );
}

final class const _Bullet({required final String _text, final String? _label}) extends StatelessWidget {

  @override
  Row build(BuildContext context)
  => Row(
    crossAxisAlignment: .start,
    spacing: 8.0,
    children: <Widget>[
      // Centered on the first line's height.
      Padding(
        padding: const EdgeInsets.only(top: 9.0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle
          ),
          child: const SizedBox.square(dimension: 6.0)
        )
      ),
      Expanded(
        child: Text.rich(
          TextSpan(
            children: <InlineSpan>[
              if(_label case final String label)
                TextSpan(text: "$label: ", style: const TextStyle(fontWeight: .w700)),
              TextSpan(text: _text)
            ]
          ),
          style: _bodyStyle
        )
      )
    ]
  );
}

/// Opens the mail app on the brand's support address.
final class const _ContactEmail() extends StatelessWidget {

  Future<void> _email(BuildContext context) async{
    final bool isOpened = await getIt<ExternalLauncher>().email(AppBrand.supportEmail);
    if(!isOpened && context.mounted)
      SnackBarMessage.showErrorMessage(context, context.l10n.couldNotOpenLink);
  }

  @override
  Align build(BuildContext context)
  => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      onPressed: () => _email(context),
      icon: const Icon(Icons.email_outlined),
      // Email addresses read left to right in every language.
      label: const Text(AppBrand.supportEmail, textDirection: .ltr)
    )
  );
}
