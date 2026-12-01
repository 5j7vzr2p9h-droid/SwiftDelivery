import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/constants/app_assets.dart';

/// A rider on a scooter riding in front of the city's skyline.
///
/// The skyline bleeds to the screen's edges, so this widget expects the full screen's width.
final class const LoginIllustration({super.key}) extends StatelessWidget {
  // Read from the SVGs' view boxes.
  static const double _riderAspectRatio = 351.63 / 306.46,
    _cityAspectRatio = 450.0 / 170.11;

  // Taken from the design: the rider is half the screen's width and the skyline starts a bit
  // below the rider's helmet, so the wheels sit on the road and the speed lines run under it.
  static const double _riderWidthFactor = 0.5,
    _cityTopFactor = 0.015;

  @override
  LayoutBuilder build(BuildContext context)
  => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints){
      final double width = constraints.maxWidth,
        riderWidth = width * _riderWidthFactor;

      // The drawing must not be mirrored in RTL.
      return Directionality(
        textDirection: .ltr,
        child: SizedBox(
          width: width,
          height: riderWidth / _riderAspectRatio,
          child: Stack(
            alignment: .topCenter,
            children: <Widget>[
              Positioned(
                top: width * _cityTopFactor,
                left: 0.0,
                right: 0.0,
                child: SvgPicture.asset(
                  AppAssets.backgroundCity,
                  width: width,
                  height: width / _cityAspectRatio
                )
              ),
              SvgPicture.asset(
                AppAssets.driverOnJoyride,
                width: riderWidth,
                height: riderWidth / _riderAspectRatio
              )
            ]
          )
        )
      );
    }
  );
}
