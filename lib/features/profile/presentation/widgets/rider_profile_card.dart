import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/rider_entity.dart';

/// Who the logged in rider is.
final class const RiderProfileCard(final RiderEntity _rider, {super.key}) extends StatelessWidget {

  @override
  AppCard build(BuildContext context)
  => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            spacing: 4.0,
            children: <Widget>[
              CircleAvatar(
                radius: 40.0,
                backgroundColor: AppColors.of(context).highlightContainer,
                foregroundImage: _rider.imageUrl == null ? null : NetworkImage(_rider.imageUrl!),
                // Shown until the image loads, or if it fails.
                child: Icon(
                  Icons.person_rounded,
                  size: 44.0,
                  color: AppColors.of(context).onHighlightContainer
                )
              ),
              const SizedBox(height: 8.0),
              Text(_rider.name, style: TextStyles.font20Weight700, textAlign: .center),
              Text(
                context.l10n.deliveryRider,
                style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
              )
            ]
          )
        ),
        if(_rider.phone case final String phone) ...<Widget>[
          const Divider(),
          _InfoRow(
            icon: Icons.phone_rounded,
            label: context.l10n.phoneNumber,
            value: phone,
            // Phone numbers read left to right in every language.
            valueDirection: .ltr
          )
        ],
        if(_rider.branchName case final String branchName) ...<Widget>[
          const Divider(),
          _InfoRow(icon: Icons.storefront_rounded, label: context.l10n.branch, value: branchName)
        ]
      ]
    )
  );
}

final class const _InfoRow({
  required final IconData _icon,
  required final String _label,
  required final String _value,
  final TextDirection? _valueDirection
}) extends StatelessWidget {

  @override
  Padding build(BuildContext context)
  => Padding(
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
        Expanded(
          child: Column(
            crossAxisAlignment: .start,
            spacing: 2.0,
            children: <Widget>[
              Text(
                _label,
                style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).subtitle)
              ),
              Text(_value, textDirection: _valueDirection, style: TextStyles.font16Weight700)
            ]
          )
        )
      ]
    )
  );
}
