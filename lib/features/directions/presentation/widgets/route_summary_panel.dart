import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/constants/numerical_values.dart';
import '../../../../core/extensions/amount_formatter.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/services/external_launcher.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../di.dart';
import '../../../orders/domain/entities/delivery_address_entity.dart';
import '../viewmodels/directions_viewmodel/directions_state.dart';

/// What's left of the way to the customer, under the map.
final class const RouteSummaryPanel(
  final DirectionsState _state,
  {
    super.key,
    required final DeliveryAddressEntity _address
  }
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
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: <Widget>[
          if(_state is RouteLoadingState)
            const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(pageContentPadding),
            child: Column(
              mainAxisSize: .min,
              crossAxisAlignment: .stretch,
              spacing: defaultItemsSeparator,
              children: <Widget>[
                switch(_state){
                  RouteGetSuccessState(hasArrived: true) => Row(
                    spacing: 8.0,
                    children: <Widget>[
                      Icon(Icons.check_circle_rounded, color: AppColors.of(context).success),
                      Expanded(
                        child: Text(
                          context.l10n.arrivedAtCustomer,
                          style: TextStyles.font18Weight700.copyWith(color: AppColors.of(context).success)
                        )
                      )
                    ]
                  ),
                  RouteGetSuccessState(
                    :final int remainingDurationInSeconds,
                    :final double remainingDistanceInMeters
                  ) => Row(
                    spacing: 8.0,
                    children: <Widget>[
                      Text(_duration(context, remainingDurationInSeconds), style: TextStyles.font22Weight700),
                      Text(
                        "• ${_distance(context, remainingDistanceInMeters)}",
                        style: TextStyles.font16Weight700.copyWith(color: AppColors.of(context).subtitle)
                      )
                    ]
                  ),
                  _ => Text(context.l10n.findingRoute, style: TextStyles.font16Weight700)
                },
                Row(
                  spacing: 4.0,
                  children: <Widget>[
                    Icon(Icons.location_on_rounded, color: Theme.of(context).colorScheme.primary),
                    Expanded(
                      child: Text(
                        _address.description,
                        maxLines: 2,
                        overflow: .ellipsis,
                        style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
                      )
                    )
                  ]
                ),
                _OpenInGoogleMapsButton(_address)
              ]
            )
          )
        ]
      )
    )
  );

  String _duration(BuildContext context, int seconds){
    // Rounded up, so the last minute doesn't read as zero.
    final int minutes = (seconds / 60).ceil();
    return minutes < 60
      ? context.l10n.durationInMinutes("$minutes")
      : context.l10n.durationInHoursAndMinutes("${minutes ~/ 60}", "${minutes % 60}");
  }

  String _distance(BuildContext context, double meters)
  => meters < 1000
    ? context.l10n.distanceInMeters("${(meters / 10).round() * 10}")
    : context.l10n.distanceInKm(((meters / 100).round() / 10).formatted);
}

/// For the rider who'd rather be guided by Google Maps itself, e.g. with the voice guidance.
final class const _OpenInGoogleMapsButton(final DeliveryAddressEntity _address) extends StatelessWidget {

  Future<void> _open(BuildContext context) async{
    final bool isOpened = await getIt<ExternalLauncher>().openDirections(
      address: _address.description,
      latitude: _address.latitude,
      longitude: _address.longitude
    );
    if(!isOpened && context.mounted)
      SnackBarMessage.showErrorMessage(context, context.l10n.couldNotOpenLink);
  }

  @override
  TextButton build(BuildContext context)
  => TextButton.icon(
    onPressed: () => _open(context),
    style: TextButton.styleFrom(
      minimumSize: const Size.fromHeight(44.0),
      backgroundColor: AppColors.of(context).mutedContainer,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12.0)))
    ),
    icon: const Icon(Icons.open_in_new_rounded, size: 20.0),
    label: Text(context.l10n.openInGoogleMaps)
  );
}
