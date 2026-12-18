import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';

/// Line icons exported from the MedWay Figma file (assets/icons).
enum AppIcon {
  building,
  pin,
  door,
  globe,
  bell,
  shield,
  help,
  map,
  history,
  profile,
  search,
  student,
  staff,
  home,
  chevron,
  back,
  check,
  locate,
  close,
  flash,
  mail,
  walk,
  qr;

  String get asset => 'assets/icons/$name.svg';

  /// Direction-sensitive icons are mirrored in right-to-left layouts.
  bool get mirrorsInRtl => this == chevron || this == back;
}

class AppIconView extends StatelessWidget {
  const AppIconView(
    this.icon, {
    super.key,
    this.size = 22,
    this.color = AppColors.navy,
    this.semanticLabel,
  });

  final AppIcon icon;
  final double size;
  final Color color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    Widget svg = SvgPicture.asset(
      icon.asset,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      semanticsLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
    );
    if (icon.mirrorsInRtl && Directionality.of(context) == TextDirection.rtl) {
      svg = Transform.flip(flipX: true, child: svg);
    }
    return svg;
  }
}
