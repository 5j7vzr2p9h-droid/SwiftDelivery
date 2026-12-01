import 'package:flutter/painting.dart';

import '../../config/brand/app_brand.dart';

// The font is set on every style, not only through the theme, because some widgets (buttons, the app bar's title)
// replace the inherited text style instead of merging with it, which would drop the theme's font.
abstract final class const TextStyles(){
  static const TextStyle
    font28Weight800 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 28.0,
      fontWeight: .w800
    ),

    font22Weight700 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 22.0,
      fontWeight: .w700
    ),

    font20Weight700 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 20.0,
      fontWeight: .w700
    ),

    font18Weight700 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 18.0,
      fontWeight: .w700
    ),

    font16Weight700 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 16.0,
      fontWeight: .w700
    ),

    font16Weight400 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 16.0
    ),

    font14Weight700 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 14.0,
      fontWeight: .w700
    ),

    font14Weight400 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 14.0
    ),

    font12Weight700 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 12.0,
      fontWeight: .w700
    ),

    font12Weight400 = TextStyle(
      fontFamily: AppBrand.fontFamily,
      fontSize: 12.0
    );
}
