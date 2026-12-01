import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/services/external_launcher.dart';
import '../../../../core/utils/snack_bar_message.dart';
import '../../../../di.dart';

/// Opens the dialer on the customer's [_phone].
final class const CallButton(
  final String _phone,
  {
    super.key,
    /// The prominent square one of the order's page, otherwise the small round one of the orders' list.
    final bool _isProminent = false
  }
) extends StatelessWidget {

  Future<void> _call(BuildContext context) async{
    final bool isOpened = await getIt<ExternalLauncher>().dial(_phone);
    if(!isOpened && context.mounted)
      SnackBarMessage.showErrorMessage(context, context.l10n.couldNotOpenLink);
  }

  @override
  IconButton build(BuildContext context)
  => IconButton(
    tooltip: context.l10n.callCustomer,
    onPressed: () => _call(context),
    style: IconButton.styleFrom(
      fixedSize: Size.square(_isProminent ? 52.0 : 40.0),
      backgroundColor: _isProminent
        ? Theme.of(context).colorScheme.primary
        : AppColors.of(context).highlightContainer,
      foregroundColor: _isProminent
        ? Theme.of(context).colorScheme.onPrimary
        : AppColors.of(context).onHighlightContainer,
      shape: _isProminent
        ? const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(14.0)))
        : const CircleBorder()
    ),
    icon: Icon(Icons.phone_rounded, size: _isProminent ? 26.0 : 20.0)
  );
}
