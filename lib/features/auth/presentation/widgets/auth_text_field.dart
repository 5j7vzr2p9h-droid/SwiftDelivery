import 'package:flutter/material.dart';

import '../../../../config/theming/app_colors.dart';
import '../../../../core/utils/text_styles.dart';

final class const AuthTextField({
  super.key,
  required final TextEditingController _textController,
  required final String _hint,
  required final IconData _icon,
  final TextInputType _keyboardType = TextInputType.text,
  final TextInputAction _textInputAction = TextInputAction.next,
  final FormFieldValidator<String>? _validator,
  final Widget? _suffix,
  final bool _enabled = true,
  final bool _obscureText = false,
  final ValueChanged<String>? _onSubmitted
}) extends StatelessWidget {

  @override
  TextFormField build(BuildContext context)
  => TextFormField(
    enabled: _enabled,
    controller: _textController,
    keyboardType: _keyboardType,
    textInputAction: _textInputAction,
    obscureText: _obscureText,
    style: TextStyles.font16Weight400,
    validator: _validator,
    onFieldSubmitted: _onSubmitted,
    decoration: InputDecoration(
      hintText: _hint,
      hintStyle: TextStyles.font16Weight400.copyWith(color: AppColors.of(context).subtitle),
      prefixIconColor: Theme.of(context).colorScheme.onSurface,
      suffixIconColor: Theme.of(context).colorScheme.onSurface,
      prefixIcon: Icon(_icon),
      suffixIcon: _suffix
    )
  );
}
