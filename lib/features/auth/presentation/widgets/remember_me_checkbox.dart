import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/text_styles.dart';

final class const RememberMeCheckbox(
  final ValueNotifier<bool> _controller,
  {super.key}
) extends StatelessWidget {

  @override
  ValueListenableBuilder<bool> build(BuildContext context)
  => ValueListenableBuilder<bool>(
    valueListenable: _controller,
    builder: (BuildContext context, bool rememberMe, Widget? _)
    => Semantics(
      checked: rememberMe,
      child: InkWell(
        onTap: () => _controller.value = !rememberMe,
        borderRadius: const BorderRadius.all(Radius.circular(8.0)),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Row(
            mainAxisSize: .min,
            children: <Widget>[
              // Drawn by hand since Material's checkbox is smaller than the design's and has a margin
              // that would push it away from the fields' edge.
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 24.0,
                height: 24.0,
                decoration: BoxDecoration(
                  color: rememberMe ? Theme.of(context).colorScheme.primary : Colors.transparent,
                  borderRadius: const BorderRadius.all(Radius.circular(4.0)),
                  border: rememberMe ? null : Border.all(color: AppColors.of(context).subtitle!, width: 1.5)
                ),
                child: rememberMe ? const Icon(Icons.check_rounded, size: 18.0, color: Colors.white) : null
              ),
              const SizedBox(width: 10.0),
              Text(context.l10n.rememberMe, style: TextStyles.font16Weight700),
              const SizedBox(width: 8.0)
            ]
          )
        )
      )
    )
  );
}
