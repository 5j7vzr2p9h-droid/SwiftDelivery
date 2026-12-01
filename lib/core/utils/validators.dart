import 'package:flutter/widgets.dart';

import '../extensions/context_l10n.dart';

abstract final class Validators {
  static FormFieldValidator<String> getPhoneNumberValidator(BuildContext context)
  => (String? value){
    final String phone = value!.trim();
    if(phone.isEmpty)
      return context.l10n.phoneIsRequired;
    else if(!RegExp(r"^(?:\+?20)?0?1[0125]\d{8}$").hasMatch(phone))
      return context.l10n.invalidPhoneNumber;
    return null;
  };

  static FormFieldValidator<String> getPasswordValidator(BuildContext context)
  => (String? value) => value!.isEmpty ? context.l10n.passwordIsRequired : null;
}
