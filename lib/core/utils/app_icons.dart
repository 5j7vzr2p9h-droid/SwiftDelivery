import 'package:flutter/widgets.dart';

/// Icons from the `AppIcons` font, built on fluttericon.com (Font Awesome 5 solid + a custom box).
///
/// To add or change icons, import `assets/fonts/app_icons_config.json` on fluttericon.com,
/// download the font, then replace `assets/fonts/AppIcons.ttf` and update the code points here.
/// Each glyph is centred in a square so it lines up with Material icons in LTR and RTL.
abstract final class const AppIcons(){

  static const String _kFontFam = 'AppIcons';

  static const IconData box = IconData(0xe800, fontFamily: _kFontFam);
  static const IconData home = IconData(0xe801, fontFamily: _kFontFam);
  static const IconData chartPie = IconData(0xe802, fontFamily: _kFontFam);
  static const IconData user = IconData(0xe803, fontFamily: _kFontFam);
  static const IconData clipboardList = IconData(0xe804, fontFamily: _kFontFam);
  static const IconData clipboardCheck = IconData(0xe805, fontFamily: _kFontFam);
  static const IconData timesCircle = IconData(0xe806, fontFamily: _kFontFam);
  static const IconData shippingFast = IconData(0xe807, fontFamily: _kFontFam);
  static const IconData motorcycle = IconData(0xe808, fontFamily: _kFontFam);
  static const IconData moneyBillWave = IconData(0xe809, fontFamily: _kFontFam);
  static const IconData handHoldingUsd = IconData(0xe80a, fontFamily: _kFontFam);
  static const IconData wallet = IconData(0xe80b, fontFamily: _kFontFam);
}
