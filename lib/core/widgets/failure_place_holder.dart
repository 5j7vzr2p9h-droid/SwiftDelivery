import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import '../errors/failures.dart';
import '../extensions/context_l10n.dart';
import '../extensions/failure_message.dart';
import '../utils/text_styles.dart';

final class const FailurePlaceHolder({
  super.key,
  required final Failure _failure,
  required final VoidCallback _onRetry
}) extends StatelessWidget {

  @override
  Column build(BuildContext context)
  => Column(
    mainAxisSize: .min,
    children: <Widget>[
      CircleAvatar(
        backgroundColor: AppColors.of(context).highlightContainer,
        radius: 48.0,
        child: Icon(
          _failure is OfflineFailure ? Icons.wifi_off_rounded : Icons.cloud_off_rounded,
          size: 44.0,
          color: AppColors.of(context).onHighlightContainer
        )
      ),
      const SizedBox(height: 16.0),
      if(_failure is OfflineFailure) ...<Widget>[
        Text(
          context.l10n.noInternetTitle,
          style: TextStyles.font18Weight700,
          textAlign: .center
        ),
        const SizedBox(height: 4.0)
      ],
      Text(
        _failure.mapFailureToMessage(context),
        style: TextStyles.font14Weight400.copyWith(color: AppColors.of(context).subtitle),
        textAlign: .center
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
