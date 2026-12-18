// Renders assets/art/logo.svg to the PNGs flutter_native_splash needs, so
// no SVG converter has to be installed. Run from the project root:
//
//   flutter test tool/render_splash_logo.dart
//   dart run flutter_native_splash:create
//
// Outputs (transparent background; the splash colour comes from pubspec):
// - assets/splash/logo.png            512 × 512: 128 pt at 4x, like the
//                                     in-app SplashScreen.logoSize
// - assets/splash/logo_android12.png  1152 × 1152 with the same 512 px logo
//                                     centred, inside Android 12's 768 px
//                                     visible circle (its diagonal is 724)
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _render(
  WidgetTester tester, {
  required double canvas,
  required double logo,
  required String path,
}) async {
  final key = GlobalKey();
  final svg = File('assets/art/logo.svg').readAsStringSync();
  tester.view.physicalSize = Size(canvas, canvas);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: RepaintBoundary(
          key: key,
          child: SizedBox.square(
            dimension: canvas,
            child: Center(
              child: SvgPicture.string(svg, width: logo, height: logo),
            ),
          ),
        ),
      ),
    ),
  );
  // The SVG is parsed off the test's fake clock.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pump();

  await tester.runAsync(() async {
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage();
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    File(path)
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes!.buffer.asUint8List());
  });
}

void main() {
  testWidgets('render splash logos', (tester) async {
    await _render(
      tester,
      canvas: 512,
      logo: 512,
      path: 'assets/splash/logo.png',
    );
    await _render(
      tester,
      canvas: 1152,
      logo: 512,
      path: 'assets/splash/logo_android12.png',
    );
  });
}
