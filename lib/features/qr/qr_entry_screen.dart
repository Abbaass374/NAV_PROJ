import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../l10n/gen/app_localizations.dart';
import '../campus/campus_providers.dart';

/// Target of a scanned QR (/b/:building/e/:entrance): records a verified
/// visit, then replaces itself with the building screen.
class QrEntryScreen extends ConsumerStatefulWidget {
  const QrEntryScreen({
    super.key,
    required this.buildingCode,
    required this.entranceCode,
  });

  final String buildingCode;
  final String entranceCode;

  @override
  ConsumerState<QrEntryScreen> createState() => _QrEntryScreenState();
}

class _QrEntryScreenState extends ConsumerState<QrEntryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(placeProvider(widget.buildingCode)) != null) {
        ref
            .read(visitsProvider.notifier)
            .recordScan(widget.buildingCode, entranceCode: widget.entranceCode);
      }
      context.pushReplacement('/building/${widget.buildingCode}?verified=1');
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(color: AppColors.orange),
            const SizedBox(height: 16),
            Text(
              AppLocalizations.of(context).qrEntryTitle,
              style: AppTypography.of(
                context,
              ).small.copyWith(color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }
}
