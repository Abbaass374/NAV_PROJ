import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/campus_map.dart';
import '../../core/widgets/navigation_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../campus/campus_models.dart';
import '../campus/campus_providers.dart';

/// 08 · Outdoor Walking Route
///
/// Demo: the route is the one drawn in the design and arrival is simulated
/// after a few seconds. Real routing (Routes API) and arrival detection come
/// in phase 2.
class NavigateScreen extends ConsumerStatefulWidget {
  const NavigateScreen({super.key, required this.placeCode, this.entranceCode});

  final String placeCode;
  final String? entranceCode;

  @override
  ConsumerState<NavigateScreen> createState() => _NavigateScreenState();
}

class _NavigateScreenState extends ConsumerState<NavigateScreen> {
  // Route end points in the design's 390 × 844 frame.
  static const _start = Offset(63 / 390, 603 / 844);
  static const _destination = Offset(304 / 390, 214 / 844);

  Timer? _arrivalTimer;
  bool _arrived = false;

  @override
  void initState() {
    super.initState();
    _arrivalTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      setState(() => _arrived = true);
    });
  }

  @override
  void dispose() {
    _arrivalTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final place = ref.watch(placeProvider(widget.placeCode));
    if (place == null) {
      return Scaffold(body: Center(child: Text(widget.placeCode)));
    }
    final entrance = place.entrances.firstWhere(
      (e) => e.code == widget.entranceCode,
      orElse: () => place.entrances.isNotEmpty
          ? place.entrances.first
          : Entrance(code: '', name: place.name, minutes: place.minutes),
    );
    final eta = DateTime.now().add(Duration(minutes: entrance.minutes));
    final padding = MediaQuery.paddingOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: CampusMapView(
                borderRadius: 0,
                currentPosition: _start,
                markers: [
                  MapMarker(
                    id: place.code,
                    position: _destination,
                    label: place.name.of(context),
                  ),
                ],
                overlay: SvgPicture.asset(
                  'assets/art/route_path.svg',
                  fit: BoxFit.fill,
                  excludeFromSemantics: true,
                ),
              ),
            ),
            // Route summary
            Positioned(
              top: padding.top + 20,
              left: 18,
              right: 18,
              child: Container(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 11, 8, 14),
                decoration: BoxDecoration(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  children: [
                    const AppIconView(
                      AppIcon.walk,
                      size: 42,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 18),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            context.kilometresText(place.distanceKm),
                            style: type.title.copyWith(color: Colors.white),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.routeEta(
                              context.minutesText(entrance.minutes),
                              context.timeText(eta),
                            ),
                            style: type.small.copyWith(
                              color: AppColors.routeSubtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: l10n.endRoute,
                      onPressed: () => goBackOrHome(context),
                      icon: const AppIconView(
                        AppIcon.close,
                        size: 22,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            PositionedDirectional(
              start: 24,
              bottom: padding.bottom + (_arrived ? 115 : 24),
              child: MapRoundButton(
                size: 35,
                semanticLabel: l10n.recenter,
                onTap: HapticFeedback.selectionClick,
                child: const AppIconView(
                  AppIcon.locate,
                  size: 19,
                  color: AppColors.muted,
                ),
              ),
            ),
            // Arrival message → scan the entrance QR code.
            Positioned(
              left: 18,
              right: 18,
              bottom: padding.bottom + 20,
              child: AnimatedSlide(
                offset: _arrived ? Offset.zero : const Offset(0, 1.6),
                duration: const Duration(milliseconds: 420),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: _arrived ? 1 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: _ArrivalCard(
                    subtitle: context.joinParts([
                      place.name.of(context),
                      entrance.name.of(context),
                    ]),
                    onTap: () => context.push(
                      '/scan?building=${place.code}&entrance=${entrance.code}',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ArrivalCard extends StatelessWidget {
  const _ArrivalCard({required this.subtitle, required this.onTap});

  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    return Semantics(
      button: true,
      liveRegion: true,
      child: Material(
        color: AppColors.success,
        borderRadius: BorderRadius.circular(13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 14, 14),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const AppIconView(
                    AppIcon.check,
                    size: 20,
                    color: AppColors.success,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.arrivedTitle,
                        style: type.heading.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: type.small.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const AppIconView(AppIcon.qr, size: 22, color: Colors.white),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
