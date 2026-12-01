import 'package:flutter/widgets.dart';

import '../enums/location_access.dart';
import 'context_l10n.dart';

extension LocationAccessMessage on LocationAccess{
  /// Why the location is needed, for a missing access.
  String message(BuildContext context)
  => this == .serviceDisabled ? context.l10n.locationServiceDisabled : context.l10n.locationPermissionDenied;

  /// What gives the missing access.
  String action(BuildContext context)
  => switch(this){
    .serviceDisabled => context.l10n.enableLocation,
    .deniedForever => context.l10n.openSettings,
    .denied || .granted => context.l10n.allowLocationAccess
  };
}
