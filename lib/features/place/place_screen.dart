import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/list_items.dart';
import '../../core/widgets/navigation_widgets.dart';
import '../../l10n/gen/app_localizations.dart';
import '../campus/campus_models.dart';
import '../campus/campus_providers.dart';
import '../campus/place_visuals.dart';

/// 07 · Place Details & Entrance (and 15 · Arabic RTL)
class PlaceScreen extends ConsumerStatefulWidget {
  const PlaceScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends ConsumerState<PlaceScreen> {
  int _tab = 1; // Entrances, as in the design.
  String? _entranceCode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final place = ref.watch(placeProvider(widget.code));
    if (place == null) return const _NotFound();

    // Rooms are reached through their building's entrances.
    final building = place.isBuilding
        ? place
        : ref.watch(placeProvider(place.buildingCode ?? ''));
    final entrances = building?.entrances ?? const <Entrance>[];
    final selected = entrances.isEmpty
        ? null
        : entrances.firstWhere(
            (e) => e.code == _entranceCode,
            orElse: () => entrances.firstWhere(
              (e) => e.recommended,
              orElse: () => entrances.first,
            ),
          );

    return PhotoSheetScaffold(
      photoSeed: building?.code ?? place.code,
      bottomAction: AppButton(
        label: l10n.navigate,
        onPressed: selected == null
            ? null
            : () => context.push(
                '/navigate/${building!.code}?entrance=${selected.code}',
              ),
      ),
      children: [
        Text(place.name.of(context), style: type.title),
        if (!context.isArabic) ...[
          const SizedBox(height: 3),
          // Arabic name under the English one, aligned to the start edge.
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              place.name.ar,
              textDirection: TextDirection.rtl,
              style: AppTypography.arabic(
                13,
                FontWeight.w400,
                22,
              ).copyWith(color: AppColors.muted),
            ),
          ),
        ],
        const SizedBox(height: 8),
        Text(
          context.placeTypeLine(place),
          style: type.small.copyWith(color: AppColors.muted),
        ),
        const SizedBox(height: 30),
        UnderlineTabs(
          labels: [l10n.overview, l10n.entrances, l10n.hours],
          index: _tab,
          onChanged: (i) => setState(() => _tab = i),
        ),
        const SizedBox(height: 29),
        ...switch (_tab) {
          0 => _overview(context, place, building),
          1 => _entrances(context, entrances, selected),
          _ => _hours(context, building),
        },
      ],
    );
  }

  List<Widget> _overview(BuildContext context, Place place, Place? building) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    return [
      Text(l10n.about, style: type.section),
      const SizedBox(height: 10),
      Text(
        place.description.of(context),
        style: type.body.copyWith(color: AppColors.muted),
      ),
      if (building != null) ...[
        const SizedBox(height: 24),
        Text(l10n.location, style: type.section),
        const SizedBox(height: 12),
        AppListRow(
          leading: const IconTile(AppIcon.building),
          title: building.name.of(context),
          subtitle: place.isBuilding
              ? l10n.directory
              : l10n.inBuilding(
                  place.floor?.of(context) ?? '',
                  building.name.of(context),
                ),
          onTap: () => context.push('/building/${building.code}'),
        ),
      ],
    ];
  }

  List<Widget> _entrances(
    BuildContext context,
    List<Entrance> entrances,
    Entrance? selected,
  ) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    return [
      Text(l10n.chooseEntrance, style: type.section),
      const SizedBox(height: 20),
      for (final e in entrances) ...[
        AppListRow(
          leading: const IconTile(AppIcon.door),
          title: e.name.of(context),
          subtitle: e.recommended
              ? context.joinParts([
                  l10n.recommended,
                  context.minutesText(e.minutes),
                ])
              : context.minutesText(e.minutes),
          selected: e == selected,
          trailing: e == selected ? const CheckBadge(size: 20) : null,
          onTap: () => setState(() => _entranceCode = e.code),
        ),
        const SizedBox(height: 24),
      ],
    ];
  }

  List<Widget> _hours(BuildContext context, Place? building) {
    final type = AppTypography.of(context);
    final hours = building?.hours ?? const <OpeningHours>[];
    return [
      Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Column(
          children: [
            for (var i = 0; i < hours.length; i++)
              Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: i == hours.length - 1
                      ? null
                      : const Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(hours[i].days.of(context), style: type.label),
                    ),
                    Text(
                      hours[i].hours.of(context),
                      style: type.small.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ];
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: const PlainBackButton(),
      ),
      body: const Center(
        child: Icon(Icons.location_off_outlined, color: AppColors.muted),
      ),
    );
  }
}
