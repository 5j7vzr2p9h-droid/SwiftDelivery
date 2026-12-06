import 'package:flutter/material.dart';

import '../../config/theming/app_colors.dart';
import '../utils/text_styles.dart';

/// One of a row of choices, filled with the primary color when it's the selected one.
final class const AppFilterChip({
  super.key,
  required final String _label,
  required final bool _isSelected,
  required final VoidCallback _onTap,
  final IconData? _icon
}) extends StatelessWidget {

  @override
  Material build(BuildContext context){
    final Color foreground = _isSelected
      ? Theme.of(context).colorScheme.onPrimary
      : AppColors.of(context).subtitle!;
    return Material(
      color: _isSelected ? Theme.of(context).colorScheme.primary : Theme.of(context).colorScheme.surface,
      shape: StadiumBorder(
        side: _isSelected ? BorderSide.none : BorderSide(color: Theme.of(context).colorScheme.outline)
      ),
      clipBehavior: .antiAlias,
      child: InkWell(
        onTap: _onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
          child: Row(
            mainAxisSize: .min,
            spacing: 6.0,
            children: <Widget>[
              if(_icon case final IconData icon) Icon(icon, size: 18.0, color: foreground),
              Text(
                _label,
                style: (_isSelected ? TextStyles.font14Weight700 : TextStyles.font14Weight400)
                  .copyWith(color: foreground)
              )
            ]
          )
        )
      )
    );
  }
}
