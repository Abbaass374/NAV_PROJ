import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/campus_map.dart';
import '../../core/widgets/list_items.dart';
import '../../core/widgets/search_field.dart';
import '../../l10n/gen/app_localizations.dart';
import '../campus/campus_data.dart';
import '../campus/campus_models.dart';
import '../campus/campus_providers.dart';
import '../campus/place_visuals.dart';

/// 05 · Home Map (and 13 · Home Map · Arabic RTL)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  PlaceCategory? _category;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final places = ref.watch(placesProvider);
    final visits = ref.watch(visitsProvider);

    // Pins: every building, or every place in the chosen category.
    final shown = places.where(
      (p) => _category == null ? p.isBuilding : p.category == _category,
    );
    final seen = <Offset>{};
    final markers = [
      for (final p in shown)
        if (seen.add(p.mapPosition))
          MapMarker(
            id: p.code,
            position: p.mapPosition,
            label: p.name.of(context),
            onTap: () => context.push('/place/${p.code}'),
          ),
    ];

    // Recent visits: the latest visit to each of the last three places.
    final recentCodes = <String>{};
    final recent = [
      for (final v in visits)
        if (recentCodes.length < 3 && recentCodes.add(v.placeCode)) v,
    ];

    // Only categories that have places get a chip.
    final chips = [
      ChipOption(
        PlaceCategory.academic,
        l10n.categoryAcademic,
        icon: Icons.school_outlined,
      ),
      ChipOption(
        PlaceCategory.lab,
        l10n.categoryLabs,
        icon: Icons.science_outlined,
      ),
      ChipOption(
        PlaceCategory.service,
        l10n.categoryServices,
        icon: Icons.support_agent_outlined,
      ),
      ChipOption(
        PlaceCategory.food,
        l10n.categoryFood,
        icon: Icons.restaurant_outlined,
      ),
      ChipOption(
        PlaceCategory.library,
        l10n.categoryLibrary,
        icon: Icons.local_library_outlined,
      ),
    ].where((c) => places.any((p) => p.category == c.value)).toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 13, 20, 20),
          children: [
            AppSearchField(
              hint: l10n.searchHint,
              onTap: () => context.go('/search'),
              trailing: IconButton(
                tooltip: l10n.scanQr,
                onPressed: () => context.push('/scan'),
                icon: const AppIconView(
                  AppIcon.qr,
                  size: 18,
                  color: AppColors.navy,
                ),
                style: IconButton.styleFrom(
                  minimumSize: const Size(40, 38),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
            const SizedBox(height: 21),
            ChipGroup<PlaceCategory?>(
              options: chips,
              selected: _category,
              // Tapping the active chip again shows everything.
              onSelected: (c) =>
                  setState(() => _category = c == _category ? null : c),
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 270,
              child: CampusMapView(
                markers: markers,
                currentPosition: CampusData.currentPosition,
                recenterLabel: l10n.recenter,
                onRecenter: HapticFeedback.selectionClick,
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.recentVisits, style: type.section),
            const SizedBox(height: 9),
            if (recent.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  l10n.noRecentVisits,
                  style: type.small.copyWith(color: AppColors.muted),
                ),
              ),
            for (final v in recent)
              if (ref.watch(placeProvider(v.placeCode)) case final place?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: AppListRow(
                    leading: placeTile(place),
                    title: place.name.of(context),
                    subtitle: context.relativeDayText(v.visitedAt),
                    onTap: () => context.push('/place/${place.code}'),
                  ),
                ),
          ],
        ),
      ),
    );
  }
}
