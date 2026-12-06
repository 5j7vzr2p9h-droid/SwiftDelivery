import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import '../constants/numerical_values.dart';
import '../utils/text_styles.dart';

/// A number the rider keeps an eye on, e.g. what they collected today.
final class const FigureTile({
  super.key,
  required final IconData _icon,
  required final Color _iconColor,
  /// Null until it's loaded, a dash keeps its place meanwhile.
  required final String? _value,
  required final String _label
}) extends StatelessWidget {

  @override
  DecoratedBox build(BuildContext context)
  => DecoratedBox(
    decoration: BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: const BorderRadius.all(Radius.circular(defaultRadius)),
      border: Border.all(color: Theme.of(context).colorScheme.outline)
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
      child: Column(
        spacing: 4.0,
        children: <Widget>[
          Icon(_icon, color: _iconColor),
          // Amounts can be long, they shrink rather than wrap.
          FittedBox(
            fit: .scaleDown,
            child: Text(_value ?? "–", maxLines: 1, style: TextStyles.font20Weight700)
          ),
          Text(
            _label,
            maxLines: 1,
            overflow: .ellipsis,
            textAlign: .center,
            style: TextStyles.font12Weight400.copyWith(color: AppColors.of(context).subtitle)
          )
        ]
      )
    )
  );
}
