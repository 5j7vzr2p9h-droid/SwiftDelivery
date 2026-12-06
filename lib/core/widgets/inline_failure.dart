import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import '../errors/failures.dart';
import '../extensions/context_l10n.dart';
import '../extensions/failure_message.dart';
import '../utils/text_styles.dart';

/// Why a part of a page failed to load, with a retry button, small enough to sit among the page's other parts.
final class const InlineFailure({
  super.key,
  required final Failure _failure,
  required final VoidCallback _onRetry
}) extends StatelessWidget {

  @override
  Column build(BuildContext context)
  => Column(
    children: <Widget>[
      Text(
        _failure.mapFailureToMessage(context),
        textAlign: .center,
        style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).subtitle)
      ),
      TextButton.icon(
        onPressed: _onRetry,
        iconAlignment: .end,
        icon: const Icon(Icons.refresh),
        label: Text(context.l10n.retry)
      )
    ]
  );
}
