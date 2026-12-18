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

enum _Filter { all, buildings, rooms, services }

/// 06 · Search Results · Bilingual (and 14 · Search Results · Arabic RTL)
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  _Filter _filter = _Filter.all;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _matchesFilter(Place p) => switch (_filter) {
    _Filter.all => true,
    _Filter.buildings => p.isBuilding,
    _Filter.rooms => !p.isBuilding,
    _Filter.services =>
      p.category == PlaceCategory.service || p.category == PlaceCategory.food,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final query = _controller.text;
    final results = searchPlaces(
      ref.watch(placesProvider),
      query,
    ).where(_matchesFilter).toList();

    final seen = <Offset>{};
    final markers = [
      for (final p in results)
        if (seen.add(p.mapPosition))
          MapMarker(
            id: p.code,
            position: p.mapPosition,
            label: p.name.of(context),
            onTap: () => context.push('/place/${p.code}'),
          ),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: false,
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          behavior: HitTestBehavior.translucent,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              AppSearchField(
                hint: l10n.searchHint,
                controller: _controller,
                onChanged: (_) => setState(() {}),
                trailing: query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: MaterialLocalizations.of(
                          context,
                        ).deleteButtonTooltip,
                        onPressed: () => setState(_controller.clear),
                        icon: const AppIconView(
                          AppIcon.close,
                          size: 16,
                          color: AppColors.muted,
                        ),
                      ),
              ),
              const SizedBox(height: 17),
              ChipGroup<_Filter>(
                options: [
                  ChipOption(_Filter.all, l10n.filterAll),
                  ChipOption(_Filter.buildings, l10n.filterBuildings),
                  ChipOption(_Filter.rooms, l10n.filterRooms),
                  ChipOption(_Filter.services, l10n.filterServices),
                ],
                selected: _filter,
                onSelected: (f) => setState(() => _filter = f),
              ),
              const SizedBox(height: 12),
              if (results.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Text(
                    l10n.noResults(query),
                    textAlign: TextAlign.center,
                    style: type.small.copyWith(color: AppColors.muted),
                  ),
                ),
              for (final p in results)
                Padding(
                  padding: const EdgeInsets.only(bottom: 11),
                  child: _ResultCard(place: p),
                ),
              const SizedBox(height: 6),
              SizedBox(
                height: 262,
                child: CampusMapView(
                  markers: markers,
                  currentPosition: CampusData.currentPosition,
                  calloutMarkerId: results.isEmpty ? null : results.first.code,
                  recenterLabel: l10n.recenter,
                  onRecenter: HapticFeedback.selectionClick,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// On English screens a result also shows its Arabic name (the bilingual
/// card in screen 06); on Arabic screens it is a plain list row (screen 14).
class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.place});

  final Place place;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    void open() => context.push('/place/${place.code}');

    if (context.isArabic) {
      return AppListRow(
        leading: placeTile(place),
        title: place.name.ar,
        subtitle: context.placeSubtitle(place),
        minHeight: 67,
        onTap: open,
      );
    }
    return AppListRow(
      leading: placeTile(place),
      title: place.name.en,
      titleStyle: type.section,
      secondary: Text(
        place.name.ar,
        textDirection: TextDirection.rtl,
        style: AppTypography.arabic(
          11,
          FontWeight.w400,
          19,
        ).copyWith(color: AppColors.muted),
      ),
      subtitle: context.placeSubtitle(place),
      minHeight: 95,
      startPadding: 12,
      gap: 12,
      onTap: open,
    );
  }
}
