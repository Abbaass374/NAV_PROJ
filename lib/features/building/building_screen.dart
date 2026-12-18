import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/list_items.dart';
import '../../core/widgets/navigation_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../campus/campus_models.dart';
import '../campus/campus_providers.dart';
import '../campus/place_visuals.dart';

/// 10 · Building Details · After QR
class BuildingScreen extends ConsumerStatefulWidget {
  const BuildingScreen({super.key, required this.code, this.verified = false});

  final String code;

  /// Opened right after scanning the entrance QR code.
  final bool verified;

  @override
  ConsumerState<BuildingScreen> createState() => _BuildingScreenState();
}

class _BuildingScreenState extends ConsumerState<BuildingScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final building = ref.watch(placeProvider(widget.code));
    if (building == null) {
      return Scaffold(
        appBar: AppBar(leading: const PlainBackButton()),
        body: Center(child: Text(widget.code)),
      );
    }

    return PhotoSheetScaffold(
      photoSeed: building.code,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: Text(building.name.of(context), style: type.title)),
            if (widget.verified)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: VerifiedChip(label: l10n.verified),
              ),
          ],
        ),
        if (!context.isArabic) ...[
          const SizedBox(height: 6),
          // Arabic name under the English one, aligned to the start edge.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              building.name.ar,
              textDirection: TextDirection.rtl,
              style: AppTypography.arabic(
                11,
                FontWeight.w400,
                19,
              ).copyWith(color: AppColors.muted),
            ),
          ),
        ],
        const SizedBox(height: 9),
        Text(
          context.placeTypeLine(building),
          style: type.caption.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 30),
        UnderlineTabs(
          labels: [l10n.directory, l10n.details],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 33),
        if (_tab == 0)
          for (final floor in building.floors) ...[
            AppListRow(
              leading: const IconTile(AppIcon.building),
              title: floor.name.of(context),
              subtitle: floor.summary.of(context),
              onTap: () => _showFloor(context, floor),
            ),
            const SizedBox(height: 31),
          ]
        else ...[
          Text(
            building.description.of(context),
            style: type.body.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          for (final h in building.hours)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(child: Text(h.days.of(context), style: type.label)),
                  Text(
                    h.hours.of(context),
                    style: type.small.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),
          Container(
            height: 150,
            decoration: BoxDecoration(
              color: AppColors.subtle,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            alignment: Alignment.center,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const AppIconView(
                  AppIcon.map,
                  size: 28,
                  color: AppColors.muted,
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.indoorMapSoon,
                  style: type.label.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  void _showFloor(BuildContext context, Floor floor) {
    final places = [
      for (final code in floor.placeCodes) ?ref.read(placeProvider(code)),
    ];
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        final type = AppTypography.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(floor.name.of(sheetContext), style: type.heading),
                const SizedBox(height: 6),
                Text(
                  floor.summary.of(sheetContext),
                  style: type.small.copyWith(color: AppColors.muted),
                ),
                if (places.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  Text(l10n.placesOnFloor, style: type.section),
                  const SizedBox(height: 10),
                  for (final p in places)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: AppListRow(
                        leading: placeTile(p),
                        title: p.name.of(sheetContext),
                        subtitle: p.category.label.of(sheetContext),
                        onTap: () {
                          Navigator.of(sheetContext).pop();
                          context.push('/place/${p.code}');
                        },
                      ),
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
