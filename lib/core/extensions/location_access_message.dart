import 'package:flutter/widgets.dart';

import '../enums/location_access.dart';
import 'context_l10n.dart';

extension LocationAccessMessage on LocationAccess{
  /// Why the location is needed, for a missing access.
  String message(BuildContext context)
  => switch(this){
    .serviceDisabled => context.l10n.locationServiceDisabled,
    .accuracyDisabled => context.l10n.locationAccuracyDisabled,
    .denied || .deniedForever || .granted => context.l10n.locationPermissionDenied
  };

  /// What gives the missing access.
  String action(BuildContext context)
  => switch(this){
    .serviceDisabled => context.l10n.enableLocation,
    .accuracyDisabled => context.l10n.enableLocationAccuracy,
    .deniedForever => context.l10n.openSettings,
    .denied || .granted => context.l10n.allowLocationAccess
  };
}
