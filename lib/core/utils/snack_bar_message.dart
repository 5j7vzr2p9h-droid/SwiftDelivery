import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import 'text_styles.dart';

abstract final class SnackBarMessage {
  static const Duration _duration = Duration(seconds: 3);

  static void showErrorMessage(BuildContext context, String message)
  => _show(
    context,
    message: message,
    icon: Icons.error,
    color: Theme.of(context).colorScheme.error,
    backgroundColor: Theme.of(context).colorScheme.errorContainer
  );

  static void showSuccessMessage(BuildContext context, String message)
  => _show(
    context,
    message: message,
    icon: Icons.check_circle,
    color: AppColors.of(context).success!,
    backgroundColor: AppColors.of(context).success!.withValues(alpha: 0.12)
  );

  static void showInfoMessage(BuildContext context, String message)
  => _show(
    context,
    message: message,
    icon: Icons.notifications_rounded,
    color: Theme.of(context).colorScheme.primary,
    backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12)
  );

  static void _show(
    BuildContext context,
    {
      required String message,
      required IconData icon,
      required Color color,
      required Color backgroundColor
    }
  ) => ScaffoldMessenger.of(context)
  ..hideCurrentSnackBar()
  ..showSnackBar(
    SnackBar(
      duration: _duration,
      behavior: .floating,
      margin: const EdgeInsets.all(16.0),
      padding: const EdgeInsets.all(12.0),
      // Opaque, so the page doesn't show through the tint.
      backgroundColor: Color.alphaBlend(backgroundColor, Colors.white),
      elevation: 0.0,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.all(Radius.circular(12.0)),
        side: BorderSide(color: color)
      ),
      content: Row(
        spacing: 8.0,
        children: <Widget>[
          Icon(icon, size: 18.0, color: color),
          Expanded(
            child: Text(
              message,
              style: TextStyles.font12Weight700.copyWith(color: color)
            )
          )
        ]
      )
    )
  );
}
