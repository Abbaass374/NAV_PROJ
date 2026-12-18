import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_icon.dart';

class MapMarker {
  const MapMarker({
    required this.id,
    required this.position,
    required this.label,
    this.onTap,
  });

  final String id;

  /// Fractions of the map's width and height (where the pin's tip points).
  final Offset position;
  final String label;
  final VoidCallback? onTap;
}

/// The illustrated campus map from the design ("Map / Campus artwork") with
/// destination pins, the blue current-location dot and a recenter button.
///
/// Geography never mirrors: pins keep their positions in right-to-left
/// layouts, as in the Arabic screens.
class CampusMapView extends StatelessWidget {
  const CampusMapView({
    super.key,
    this.markers = const [],
    this.currentPosition,
    this.calloutMarkerId,
    this.onRecenter,
    this.recenterLabel,
    this.overlay,
    this.borderRadius = 10,
    this.recenterSize = 32,
    this.recenterInset = const EdgeInsets.only(right: 9, bottom: 7),
  });

  final List<MapMarker> markers;
  final Offset? currentPosition;

  /// Shows a white name label under this marker's pin.
  final String? calloutMarkerId;
  final VoidCallback? onRecenter;
  final String? recenterLabel;

  /// Drawn above the artwork and below the pins (e.g. a walking route).
  final Widget? overlay;
  final double borderRadius;
  final double recenterSize;
  final EdgeInsets recenterInset;

  static const _pinSize = Size(25, 33);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: ColoredBox(
        color: AppColors.mapGround,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final h = constraints.maxHeight;
            MapMarker? callout;
            for (final m in markers) {
              if (m.id == calloutMarkerId) callout = m;
            }
            return Stack(
              clipBehavior: Clip.hardEdge,
              textDirection: TextDirection.ltr,
              children: [
                Positioned.fill(
                  child: SvgPicture.asset(
                    'assets/art/campus_map.svg',
                    fit: BoxFit.fill,
                    excludeFromSemantics: true,
                  ),
                ),
                if (overlay != null) Positioned.fill(child: overlay!),
                if (currentPosition != null)
                  Positioned(
                    left: currentPosition!.dx * w - 15,
                    top: currentPosition!.dy * h - 15,
                    child: const _CurrentLocationDot(),
                  ),
                for (final m in markers)
                  Positioned(
                    left: m.position.dx * w - _pinSize.width / 2,
                    top: m.position.dy * h - _pinSize.height,
                    child: Semantics(
                      button: m.onTap != null,
                      label: m.label,
                      child: GestureDetector(
                        onTap: m.onTap,
                        child: SvgPicture.asset(
                          'assets/art/map_pin.svg',
                          width: _pinSize.width,
                          height: _pinSize.height,
                        ),
                      ),
                    ),
                  ),
                if (callout != null)
                  Positioned(
                    left: (callout.position.dx * w - 80).clamp(8, w - 168),
                    top: callout.position.dy * h + 28,
                    width: 160,
                    child: _Callout(label: callout.label),
                  ),
                if (onRecenter != null)
                  Positioned(
                    right: recenterInset.right,
                    bottom: recenterInset.bottom,
                    child: MapRoundButton(
                      size: recenterSize,
                      onTap: onRecenter!,
                      semanticLabel: recenterLabel,
                      child: AppIconView(
                        AppIcon.locate,
                        size: recenterSize * 0.56,
                        color: AppColors.muted,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CurrentLocationDot extends StatelessWidget {
  const _CurrentLocationDot();

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/art/current_location.svg',
      width: 30,
      height: 30,
      excludeFromSemantics: true,
    );
  }
}

class _Callout extends StatelessWidget {
  const _Callout({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(7),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14102B42),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          label,
          style: AppTypography.of(
            context,
          ).caption.copyWith(color: AppColors.navy),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}

/// White circular map control (recenter, back on photos).
class MapRoundButton extends StatelessWidget {
  const MapRoundButton({
    super.key,
    required this.size,
    required this.onTap,
    required this.child,
    this.semanticLabel,
  });

  final double size;
  final VoidCallback onTap;
  final Widget child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Colors.white,
        shape: const CircleBorder(),
        elevation: 0,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
