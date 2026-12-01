import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import '../errors/failures.dart';
import '../extensions/context_l10n.dart';
import '../extensions/failure_message.dart';
import '../utils/text_styles.dart';

/// The end of a paginated list: a loader while the next page loads,
/// or why it failed with a retry button.
final class const LoadMoreFooter({
  super.key,
  required final Failure? _failure,
  required final VoidCallback _onRetry
}) extends StatelessWidget {

  @override
  Widget build(BuildContext context)
  => switch(_failure){
    null => const Center(child: CircularProgressIndicator()),
    final Failure failure => Column(
      children: <Widget>[
        Text(
          failure.mapFailureToMessage(context),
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
    )
  };
}
