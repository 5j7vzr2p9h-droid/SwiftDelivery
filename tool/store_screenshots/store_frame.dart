import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:white_label_delivery/config/brand/app_brand.dart';

/// A device the screenshots are taken for, with the canvas its store asks for.
final class StoreDevice {
  final String name;
  /// The screenshot's size in logical pixels, times [pixelRatio] it's the size the store asks for.
  final Size canvas;
  final double pixelRatio;
  /// The app's screen in logical pixels, with the system's insets.
  final Size screen;
  final EdgeInsets safeArea;
  final bool isTablet;
  /// Android's status bar and gesture bar instead of the iPhone's.
  final bool isAndroid;

  const StoreDevice({
    required this.name,
    required this.canvas,
    required this.pixelRatio,
    required this.screen,
    required this.safeArea,
    required this.isTablet,
    this.isAndroid = false
  });

  /// iPhone 15/16 (6.1", Dynamic Island): 1179 × 2556.
  static const StoreDevice iPhone = StoreDevice(
    name: "iphone_6.1",
    canvas: Size(393.0, 852.0),
    pixelRatio: 3.0,
    screen: Size(393.0, 852.0),
    safeArea: EdgeInsets.only(top: 59.0, bottom: 34.0),
    isTablet: false
  );

  /// iPad Pro 12.9" / 13": 2048 × 2732.
  static const StoreDevice iPad = StoreDevice(
    name: "ipad_13",
    canvas: Size(1024.0, 1366.0),
    pixelRatio: 2.0,
    // An 11" iPad's width, so the app isn't lost on the canvas; the 13" one's proportions.
    screen: Size(834.0, 1112.0),
    safeArea: EdgeInsets.only(top: 24.0, bottom: 20.0),
    isTablet: true
  );

  /// An Android phone (20:9, a punch-hole camera), on Google Play's 9:16: 1080 × 1920.
  /// Play takes no picture longer than twice its width, so the iPhone's can't go there.
  static const StoreDevice androidPhone = StoreDevice(
    name: "android_phone",
    canvas: Size(360.0, 640.0),
    pixelRatio: 3.0,
    screen: Size(412.0, 892.0),
    safeArea: EdgeInsets.only(top: 32.0, bottom: 20.0),
    isTablet: false,
    isAndroid: true
  );
}

/// The store's picture: the brand's background, a headline, and the app's screen in a device.
final class StoreFrame extends StatelessWidget {
  final StoreDevice device;
  final String title, subtitle;
  /// The app, laid out at the [device]'s screen size.
  final Widget app;
  /// Whether the status bar's text is light, over a dark screen (e.g. behind a dialog's barrier).
  final bool isStatusBarOverDim;

  const StoreFrame({
    super.key,
    required this.device,
    required this.title,
    required this.subtitle,
    required this.app,
    this.isStatusBarOverDim = false
  });

  @override
  Widget build(BuildContext context){
    final Size canvas = device.canvas;
    final bool isTablet = device.isTablet, isAndroid = device.isAndroid;
    // Play's canvas is shorter than the iPhone's: a tighter caption leaves the device its room.
    final double captionTop = isTablet ? 84.0 : isAndroid ? 34.0 : 58.0,
      titleSize = isTablet ? 56.0 : isAndroid ? 26.0 : 31.0,
      subtitleSize = isTablet ? 26.0 : isAndroid ? 14.0 : 15.5,
      captionHeight = isTablet ? 190.0 : isAndroid ? 84.0 : 116.0,
      bezel = isTablet ? 18.0 : isAndroid ? 9.0 : 11.0,
      screenRadius = isTablet ? 34.0 : isAndroid ? 38.0 : 47.0;

    // The device takes what's left under the caption, and runs off the bottom a bit. Not on Android: there the
    // bottom bar would be what runs off, the one the scenes tap, and a tap off the canvas hits nothing.
    final double availableHeight = canvas.height - captionTop - captionHeight + (isTablet ? 40.0 : isAndroid ? -14.0 : 36.0);
    final double scale = math.min(
      (availableHeight - bezel * 2) / device.screen.height,
      (canvas.width * (isTablet ? 0.80 : 0.84) - bezel * 2) / device.screen.width
    );
    final Size screen = device.screen * scale;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox.fromSize(
        size: canvas,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: <Widget>[
            const Positioned.fill(child: _Background()),
            Positioned(
              top: captionTop,
              left: 28.0,
              right: 28.0,
              height: captionHeight,
              child: Column(
                children: <Widget>[
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppBrand.fontFamily,
                      fontWeight: FontWeight.w800,
                      fontSize: titleSize,
                      height: 1.25,
                      color: AppBrand.onPrimary
                    )
                  ),
                  SizedBox(height: isTablet ? 18.0 : 10.0),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppBrand.fontFamily,
                      fontSize: subtitleSize,
                      height: 1.4,
                      color: AppBrand.onPrimary.withValues(alpha: 0.78)
                    )
                  )
                ]
              )
            ),
            Positioned(
              top: captionTop + captionHeight,
              left: (canvas.width - screen.width) / 2 - bezel,
              child: _Device(
                device: device,
                scale: scale,
                bezel: bezel,
                screenRadius: screenRadius,
                isStatusBarOverDim: isStatusBarOverDim,
                app: app
              )
            )
          ]
        )
      )
    );
  }
}

final class _Background extends StatelessWidget {
  const _Background();

  @override
  Widget build(BuildContext context)
  => const DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[Color(0xFFFFD54A), AppBrand.primary, Color(0xFFFFB300)]
      )
    ),
    child: CustomPaint(painter: _RingsPainter())
  );
}

/// Soft rings in the corners, so the yellow isn't flat.
final class _RingsPainter extends CustomPainter {
  const _RingsPainter();

  @override
  void paint(Canvas canvas, Size size){
    final Paint ring = Paint()
      ..style = PaintingStyle.stroke
      ..color = Colors.white.withValues(alpha: 0.16);
    final double unit = size.width;
    for(final (Offset center, double radius) in <(Offset, double)>[
      (Offset(unit * 0.95, size.height * 0.06), unit * 0.22),
      (Offset(unit * 0.95, size.height * 0.06), unit * 0.34),
      (Offset(unit * 0.02, size.height * 0.62), unit * 0.30),
      (Offset(unit * 0.02, size.height * 0.62), unit * 0.44)
    ]){
      ring.strokeWidth = unit * 0.018;
      canvas.drawCircle(center, radius, ring);
    }
    canvas.drawCircle(
      Offset(unit * 0.12, size.height * 0.085),
      unit * 0.05,
      Paint()..color = Colors.white.withValues(alpha: 0.22)
    );
  }

  @override
  bool shouldRepaint(_RingsPainter oldDelegate) => false;
}

final class _Device extends StatelessWidget {
  final StoreDevice device;
  final double scale, bezel, screenRadius;
  final bool isStatusBarOverDim;
  final Widget app;

  const _Device({
    required this.device,
    required this.scale,
    required this.bezel,
    required this.screenRadius,
    required this.isStatusBarOverDim,
    required this.app
  });

  @override
  Widget build(BuildContext context){
    final Size screen = device.screen;
    final Color onScreen = isStatusBarOverDim ? Colors.white : const Color(0xFF111111);
    return Container(
      padding: EdgeInsets.all(bezel),
      decoration: BoxDecoration(
        color: const Color(0xFF141417),
        borderRadius: BorderRadius.circular(screenRadius * scale + bezel),
        border: Border.all(color: const Color(0xFF3A3A40), width: 1.5),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x55000000), blurRadius: 40.0, offset: Offset(0.0, 18.0)),
          BoxShadow(color: Color(0x22000000), blurRadius: 8.0, offset: Offset(0.0, 3.0))
        ]
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(screenRadius * scale),
        child: SizedBox.fromSize(
          size: screen * scale,
          child: FittedBox(
            child: SizedBox.fromSize(
              size: screen,
              child: MediaQuery(
                data: MediaQueryData(
                  size: screen,
                  devicePixelRatio: device.pixelRatio,
                  padding: device.safeArea,
                  viewPadding: device.safeArea
                ),
                child: Stack(
                  children: <Widget>[
                    Positioned.fill(child: app),
                    Positioned(
                      top: 0.0,
                      left: 0.0,
                      right: 0.0,
                      height: device.safeArea.top,
                      child: IgnorePointer(child: _StatusBar(device: device, color: onScreen))
                    ),
                    Positioned(
                      bottom: device.isTablet ? 6.0 : 8.0,
                      left: 0.0,
                      right: 0.0,
                      child: Center(
                        child: Container(
                          width: device.isTablet ? 320.0 : device.isAndroid ? 108.0 : 140.0,
                          height: device.isAndroid ? 4.0 : 5.0,
                          decoration: BoxDecoration(
                            color: onScreen,
                            borderRadius: BorderRadius.circular(3.0)
                          )
                        )
                      )
                    )
                  ]
                )
              )
            )
          )
        )
      )
    );
  }
}

/// The system's status bar, drawn since a widget test has none.
final class _StatusBar extends StatelessWidget {
  final StoreDevice device;
  final Color color;

  const _StatusBar({required this.device, required this.color});

  @override
  Widget build(BuildContext context){
    if(device.isAndroid)
      return _AndroidStatusBar(color: color);
    final bool isTablet = device.isTablet;
    final TextStyle timeStyle = TextStyle(
      fontFamily: "StatusBar",
      fontWeight: FontWeight.w600,
      fontSize: isTablet ? 15.0 : 17.0,
      color: color
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: <Widget>[
          if(!isTablet)
            Positioned(
              top: 11.0,
              left: 0.0,
              right: 0.0,
              child: Center(
                child: Container(
                  width: 124.0,
                  height: 36.0,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(18.0)
                  )
                )
              )
            ),
          Positioned.fill(
            child: Padding(
              padding: isTablet
                ? const EdgeInsets.fromLTRB(22.0, 4.0, 20.0, 0.0)
                : const EdgeInsets.fromLTRB(52.0, 18.0, 34.0, 0.0),
              child: Row(
                crossAxisAlignment: isTablet ? CrossAxisAlignment.center : CrossAxisAlignment.start,
                children: <Widget>[
                  Text("9:41", style: timeStyle),
                  if(isTablet) ...<Widget>[
                    const SizedBox(width: 8.0),
                    Text("Tue Dec 8", style: timeStyle.copyWith(fontWeight: FontWeight.w500))
                  ],
                  const Spacer(),
                  Icon(Icons.signal_cellular_alt_rounded, size: isTablet ? 16.0 : 19.0, color: color),
                  const SizedBox(width: 5.0),
                  Icon(Icons.wifi_rounded, size: isTablet ? 16.0 : 19.0, color: color),
                  const SizedBox(width: 6.0),
                  _Battery(color: color, isTablet: isTablet)
                ]
              )
            )
          )
        ]
      )
    );
  }
}

final class _Battery extends StatelessWidget {
  final Color color;
  final bool isTablet;

  const _Battery({required this.color, required this.isTablet});

  @override
  Widget build(BuildContext context){
    final double width = isTablet ? 24.0 : 26.0, height = isTablet ? 11.5 : 12.5;
    return Padding(
      padding: EdgeInsets.only(top: isTablet ? 0.0 : 3.0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: width,
            height: height,
            padding: const EdgeInsets.all(1.8),
            decoration: BoxDecoration(
              border: Border.all(color: color.withValues(alpha: 0.4), width: 1.0),
              borderRadius: BorderRadius.circular(3.5)
            ),
            child: DecoratedBox(
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(1.8))
            )
          ),
          const SizedBox(width: 1.2),
          Container(
            width: 1.6,
            height: 4.0,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.45),
              borderRadius: const BorderRadius.horizontal(right: Radius.circular(1.0))
            )
          )
        ]
      )
    );
  }
}

/// Android's status bar: the time on the left, a punch-hole camera in the middle, the icons on the right.
final class _AndroidStatusBar extends StatelessWidget {
  final Color color;

  const _AndroidStatusBar({required this.color});

  @override
  Widget build(BuildContext context)
  => Directionality(
    textDirection: TextDirection.ltr,
    child: Stack(
      children: <Widget>[
        Center(
          child: Container(
            width: 15.0,
            height: 15.0,
            decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle)
          )
        ),
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22.0),
            child: Row(
              children: <Widget>[
                Text(
                  "9:41",
                  style: TextStyle(fontFamily: "StatusBar", fontWeight: FontWeight.w500, fontSize: 14.5, color: color)
                ),
                const Spacer(),
                Icon(Icons.wifi_rounded, size: 17.0, color: color),
                const SizedBox(width: 3.0),
                Icon(Icons.signal_cellular_alt_rounded, size: 17.0, color: color),
                const SizedBox(width: 2.0),
                Icon(Icons.battery_full_rounded, size: 17.0, color: color)
              ]
            )
          )
        )
      ]
    )
  );
}

/// Google Play's feature graphic, 1024 × 500: the logo, the name and a line about the app, beside its home screen.
final class FeatureGraphic extends StatelessWidget {
  static const Size canvas = Size(512.0, 250.0);
  static const double pixelRatio = 2.0;

  final ui.Image logo;
  final String tagline;
  /// The app, laid out at the Android phone's screen size.
  final Widget app;

  const FeatureGraphic({super.key, required this.logo, required this.tagline, required this.app});

  @override
  Widget build(BuildContext context){
    const StoreDevice device = StoreDevice.androidPhone;
    const double scale = 0.40, bezel = 6.0;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SizedBox.fromSize(
        size: canvas,
        child: Stack(
          clipBehavior: Clip.hardEdge,
          children: <Widget>[
            const Positioned.fill(child: _Background()),
            // Runs off the bottom: the header and the day's summary are what show.
            Positioned(
              top: 30.0,
              left: 42.0,
              child: _Device(
                device: device,
                scale: scale,
                bezel: bezel,
                screenRadius: 38.0,
                isStatusBarOverDim: false,
                app: app
              )
            ),
            Positioned(
              top: 0.0,
              bottom: 0.0,
              right: 40.0,
              width: 236.0,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 64.0,
                    height: 64.0,
                    clipBehavior: Clip.antiAlias,
                    // No shadow: a test draws it without its blur, as a solid block.
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.0),
                      border: Border.all(color: const Color(0x1F000000), width: 1.0)
                    ),
                    child: RawImage(image: logo, fit: BoxFit.cover, filterQuality: FilterQuality.high)
                  ),
                  const SizedBox(height: 16.0),
                  const Text(
                    AppBrand.name,
                    style: TextStyle(
                      // The brand's font has Arabic and digits only, and a test has no system font to fall back on.
                      fontFamily: "StatusBar",
                      fontWeight: FontWeight.w700,
                      fontSize: 34.0,
                      height: 1.1,
                      color: AppBrand.onPrimary
                    )
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    tagline,
                    style: TextStyle(
                      fontFamily: AppBrand.fontFamily,
                      fontSize: 15.0,
                      height: 1.45,
                      color: AppBrand.onPrimary.withValues(alpha: 0.78)
                    )
                  )
                ]
              )
            )
          ]
        )
      )
    );
  }
}
