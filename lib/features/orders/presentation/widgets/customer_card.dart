import 'package:flutter/material.dart';

import '../../../../config/routing/routes.dart';
import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/app_card.dart';
import '../../domain/entities/delivery_address_entity.dart';
import '../../domain/entities/order_details_entity.dart';
import 'call_button.dart';

/// Who the order goes to, and where.
final class const CustomerCard(final OrderDetailsEntity _order, {super.key}) extends StatelessWidget {

  @override
  AppCard build(BuildContext context)
  => AppCard(
    padding: EdgeInsets.zero,
    child: Column(
      children: <Widget>[
        Padding(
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
                  child: Icon(Icons.person_rounded, color: AppColors.of(context).subtitle)
                )
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: .start,
                  spacing: 2.0,
                  children: <Widget>[
                    Text(_order.customerName, style: TextStyles.font16Weight700),
                    Text(
                      _order.customerPhone,
                      // Phone numbers read left to right in every language.
                      textDirection: .ltr,
                      style: TextStyles.font16Weight700
                    )
                  ]
                )
              ),
              CallButton(_order.customerPhone, isProminent: true)
            ]
          )
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(defaultItemsSeparator),
          child: Column(
            crossAxisAlignment: .start,
            spacing: 4.0,
            children: <Widget>[
              Row(
                spacing: 4.0,
                children: <Widget>[
                  Icon(Icons.location_on_rounded, color: Theme.of(context).colorScheme.primary),
                  Text(context.l10n.address, style: TextStyles.font16Weight700)
                ]
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 28.0),
                child: Text(
                  _order.address.description,
                  style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
                )
              ),
              if(_order.note case final String note) ...<Widget>[
                const SizedBox(height: 4.0),
                Row(
                  spacing: 4.0,
                  children: <Widget>[
                    Icon(Icons.sticky_note_2_outlined, color: Theme.of(context).colorScheme.primary),
                    Text(context.l10n.customerNote, style: TextStyles.font16Weight700)
                  ]
                ),
                Padding(
                  padding: const EdgeInsetsDirectional.only(start: 28.0),
                  child: Text(
                    note,
                    style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
                  )
                )
              ],
              const SizedBox(height: 8.0),
              _OpenMapButton(_order.address)
            ]
          )
        )
      ]
    )
  );
}

/// Opens the way to the customer on the app's own map.
final class const _OpenMapButton(final DeliveryAddressEntity _address) extends StatelessWidget {

  @override
  TextButton build(BuildContext context)
  => TextButton.icon(
    onPressed: () => Navigator.pushNamed<void>(context, Routes.directions, arguments: _address),
    style: TextButton.styleFrom(
      minimumSize: const Size.fromHeight(44.0),
      backgroundColor: AppColors.of(context).mutedContainer,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12.0)))
    ),
    icon: const Icon(Icons.map_outlined, size: 20.0),
    label: Text(context.l10n.openAddressOnMap)
  );
}
