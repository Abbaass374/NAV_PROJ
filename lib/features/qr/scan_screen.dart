import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/navigation_widgets.dart';
import '../../l10n/gen/app_localizations.dart';

/// 09 · QR Scanner
///
/// The camera preview (mobile_scanner) is not added yet, so the frame
/// simulates a scan of the given building entrance when tapped.
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key, this.buildingCode, this.entranceCode});

  final String? buildingCode;
  final String? entranceCode;

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen>
    with SingleTickerProviderStateMixin {
  late final _sweep = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1800),
  )..repeat(reverse: true);
  bool _flash = false;

  @override
  void dispose() {
    _sweep.dispose();
    super.dispose();
  }

  void _simulateScan() {
    HapticFeedback.mediumImpact();
    final building = widget.buildingCode ?? 'LIB';
    final entrance = widget.entranceCode ?? 'LIB-N';
    context.pushReplacement('/b/$building/e/$entrance');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.scannerBackground,
        body: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    const PlainBackButton(color: Colors.white),
                    const Spacer(),
                    IconButton(
                      tooltip: l10n.flash,
                      isSelected: _flash,
                      onPressed: () => setState(() => _flash = !_flash),
                      icon: AppIconView(
                        AppIcon.flash,
                        size: 19,
                        color: _flash
                            ? AppColors.orange
                            : AppColors.scannerIcon,
                      ),
                    ),
                  ],
                ),
              ),
              // Camera area
              Expanded(
                flex: 5,
                child: GestureDetector(
                  onTap: _simulateScan,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        center: const Alignment(0, 0.1),
                        radius: 0.9,
                        colors: [
                          Color.lerp(
                            const Color(0xFF4A5A62),
                            Colors.white,
                            _flash ? 0.25 : 0,
                          )!,
                          const Color(0xFF243139),
                        ],
                      ),
                    ),
                    child: Center(
                      child: Semantics(
                        button: true,
                        label: l10n.scanQr,
                        child: SizedBox.square(
                          dimension: 266,
                          child: Stack(
                            children: [
                              SvgPicture.asset(
                                'assets/art/scanner_corners.svg',
                                width: 266,
                                height: 266,
                              ),
                              if (!reduceMotion)
                                AnimatedBuilder(
                                  animation: _sweep,
                                  builder: (context, _) => Positioned(
                                    left: 24,
                                    right: 24,
                                    top: 24 + _sweep.value * 216,
                                    child: Container(
                                      height: 2,
                                      decoration: BoxDecoration(
                                        color: AppColors.orange,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.orange.withValues(
                                              alpha: 0.6,
                                            ),
                                            blurRadius: 10,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(25, 27, 25, 16),
                  child: Column(
                    children: [
                      Text(
                        l10n.scanTitle,
                        textAlign: TextAlign.center,
                        style: type.heading.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        l10n.scanDemoHint,
                        textAlign: TextAlign.center,
                        style: type.small.copyWith(
                          color: AppColors.scannerIcon.withValues(alpha: 0.7),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
