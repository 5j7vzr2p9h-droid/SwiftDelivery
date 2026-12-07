import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';

final class const LogoutConfirmationDialog._() extends StatelessWidget {

  /// Completes with true when the rider confirmed.
  static Future<bool> show(BuildContext context)
  => showDialog<bool>(
    context: context,
    builder: (BuildContext _) => const LogoutConfirmationDialog._()
  ).then<bool>((bool? isConfirmed) => isConfirmed ?? false);

  @override
  Dialog build(BuildContext context){
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Dialog(
      insetPadding: const EdgeInsets.all(24.0),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: <Widget>[
            Center(
              child: CircleAvatar(
                radius: 32.0,
                backgroundColor: colorScheme.errorContainer,
                child: Icon(Icons.logout_rounded, size: 32.0, color: colorScheme.error)
              )
            ),
            const SizedBox(height: 16.0),
            Text(context.l10n.logoutConfirmationTitle, textAlign: .center, style: TextStyles.font20Weight700),
            const SizedBox(height: 4.0),
            Text(
              context.l10n.logoutConfirmationMessage,
              textAlign: .center,
              style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle)
            ),
            const SizedBox(height: 20.0),
            Row(
              spacing: 12.0,
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: Text(context.l10n.cancel)
                  )
                ),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context, true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: colorScheme.error,
                      foregroundColor: colorScheme.onError
                    ),
                    child: FittedBox(child: Text(context.l10n.logout))
                  )
                )
              ]
            )
          ]
        )
      )
    );
  }
}
