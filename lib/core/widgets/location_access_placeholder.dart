import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import '../enums/location_access.dart';
import '../extensions/location_access_message.dart';
import '../utils/text_styles.dart';

/// In place of what needs the location, while the app can't read it.
final class const LocationAccessPlaceholder(
  final LocationAccess _access,
  {
    super.key,
    /// Asks for the access again, or opens the settings where it's given.
    required final VoidCallback _onFix
  }
) extends StatelessWidget {

  @override
  Column build(BuildContext context)
  => Column(
    mainAxisSize: .min,
    children: <Widget>[
      CircleAvatar(
        backgroundColor: AppColors.of(context).highlightContainer,
        radius: 48.0,
        child: Icon(
          _access == .serviceDisabled || _access == .accuracyDisabled ? Icons.location_off_rounded : Icons.location_disabled_rounded,
          size: 44.0,
          color: AppColors.of(context).onHighlightContainer
        )
      ),
      const SizedBox(height: 16.0),
      Text(
        _access.message(context),
        style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle),
        textAlign: .center
      ),
      const SizedBox(height: 8.0),
      TextButton.icon(
        onPressed: _onFix,
        icon: const Icon(Icons.my_location_rounded),
        label: Text(_access.action(context))
      )
    ]
  );
}
