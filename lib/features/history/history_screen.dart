import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/widgets/app_chip.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/list_items.dart';
import '../../core/widgets/place_photo.dart';
import '../../l10n/gen/app_localizations.dart';
import '../campus/campus_models.dart';
import '../campus/campus_providers.dart';

enum _Filter { all, buildings, services, labs }

/// 11 · Visit History — swipe a visit to delete it, or clear them all.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _Filter _filter = _Filter.all;

  bool _matches(Place p) => switch (_filter) {
    _Filter.all => true,
    _Filter.buildings => p.isBuilding,
    _Filter.services =>
      p.category == PlaceCategory.service || p.category == PlaceCategory.food,
    _Filter.labs => p.category == PlaceCategory.lab,
  };

  Future<void> _confirmClear() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.clearAllTitle),
        content: Text(l10n.clearAllBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.danger),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (ok ?? false) ref.read(visitsProvider.notifier).clear();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final type = AppTypography.of(context);
    final visits = ref.watch(visitsProvider);
    final items = [
      for (final v in visits)
        if (ref.watch(placeProvider(v.placeCode)) case final p?
            when _matches(p))
          (v, p),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 17, 20, 20),
          children: [
            Row(
              children: [
                Expanded(child: Text(l10n.visitHistory, style: type.title)),
                if (visits.isNotEmpty)
                  TextButton(
                    onPressed: _confirmClear,
                    style: TextButton.styleFrom(
                      foregroundColor: AppColors.orange,
                    ),
                    child: Text(
                      l10n.clearAll,
                      style: type.label.copyWith(color: AppColors.orange),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            ChipGroup<_Filter>(
              options: [
                ChipOption(_Filter.all, l10n.filterAll),
                ChipOption(_Filter.buildings, l10n.filterBuildings),
                ChipOption(_Filter.services, l10n.filterServices),
                ChipOption(_Filter.labs, l10n.filterLabs),
              ],
              selected: _filter,
              onSelected: (f) => setState(() => _filter = f),
            ),
            const SizedBox(height: 14),
            if (items.isEmpty) _EmptyHistory(type: type),
            for (final (visit, place) in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 17),
                child: Dismissible(
                  key: ValueKey(visit.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    decoration: BoxDecoration(
                      color: AppColors.danger,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    alignment: AlignmentDirectional.centerEnd,
                    padding: const EdgeInsetsDirectional.only(end: 20),
                    child: const Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                    ),
                  ),
                  onDismissed: (_) {
                    ref.read(visitsProvider.notifier).remove(visit.id);
                    ScaffoldMessenger.of(context)
                      ..hideCurrentSnackBar()
                      ..showSnackBar(
                        SnackBar(
                          content: Text(l10n.visitDeleted),
                          action: SnackBarAction(
                            label: l10n.undo,
                            textColor: AppColors.orange,
                            onPressed: () => ref
                                .read(visitsProvider.notifier)
                                .restore(visit),
                          ),
                        ),
                      );
                  },
                  child: AppListRow(
                    leading: SizedBox.square(
                      dimension: 58,
                      child: PlacePhoto(
                        seed: place.buildingCode ?? place.code,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    title: place.name.of(context),
                    titleStyle: type.section,
                    subtitle: context.joinParts([
                      context.dayText(visit.visitedAt),
                      context.timeText(visit.visitedAt),
                    ]),
                    minHeight: 78,
                    startPadding: 8,
                    gap: 15,
                    trailing: visit.verified
                        ? CheckBadge(semanticLabel: l10n.verifiedVisit)
                        : null,
                    onTap: () => context.push('/place/${place.code}'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyHistory extends StatelessWidget {
  const _EmptyHistory({required this.type});

  final AppTypography type;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 16),
      child: Column(
        children: [
          const IconTile(AppIcon.history),
          const SizedBox(height: 14),
          Text(l10n.noVisits, style: type.section, textAlign: TextAlign.center),
          const SizedBox(height: 6),
          Text(
            l10n.noVisitsBody,
            textAlign: TextAlign.center,
            style: type.small.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
