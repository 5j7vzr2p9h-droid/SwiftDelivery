import 'package:flutter/widgets.dart';

import '../extensions/context_l10n.dart';

abstract final class Validators {
  static FormFieldValidator<String> getUsernameValidator(BuildContext context)
  => (String? value) => value!.trim().isEmpty ? context.l10n.usernameIsRequired : null;

  static FormFieldValidator<String> getPasswordValidator(BuildContext context)
  => (String? value) => value!.isEmpty ? context.l10n.passwordIsRequired : null;
}
