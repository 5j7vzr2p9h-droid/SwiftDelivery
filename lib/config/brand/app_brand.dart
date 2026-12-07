import 'package:flutter/painting.dart';

/// What changes from one brand to another, everything else reads it from here.
abstract final class AppBrand {
  static const String name = "Swift Delivery",
    fontFamily = "Ooredoo",
    // The privacy policy gives it as the way to ask for the account's deletion, so the stores expect it answered.
    supportEmail = "info@g-empire.net";
  static const Color primary = Color(0xFFFFC20E),
    onPrimary = Color(0xFF1B1B1F);
}
