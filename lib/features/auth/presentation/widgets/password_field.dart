import 'package:flutter/material.dart';

import '../../../../core/extensions/context_l10n.dart';
import '../../../../core/utils/validators.dart';
import 'auth_text_field.dart';

final class const PasswordField({
  super.key,
  required final TextEditingController _textController,
  final bool _enabled = true,
  final ValueChanged<String>? _onSubmitted
}) extends StatefulWidget {

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

final class _PasswordFieldState extends State<PasswordField> {
  final ValueNotifier<bool> _isObscured = ValueNotifier<bool>(true);

  @override
  void dispose(){
    _isObscured.dispose();
    super.dispose();
  }

  @override
  ValueListenableBuilder<bool> build(BuildContext context)
  => ValueListenableBuilder<bool>(
    valueListenable: _isObscured,
    builder: (BuildContext context, bool isObscured, Widget? _)
    => AuthTextField(
      enabled: widget._enabled,
      textController: widget._textController,
      hint: context.l10n.password,
      icon: Icons.lock_rounded,
      keyboardType: .visiblePassword,
      textInputAction: .done,
      obscureText: isObscured,
      validator: Validators.getPasswordValidator(context),
      onSubmitted: widget._onSubmitted,
      suffix: IconButton(
        onPressed: () => _isObscured.value = !isObscured,
        icon: Icon(isObscured ? Icons.visibility_outlined : Icons.visibility_off_outlined)
      )
    )
  );
}
