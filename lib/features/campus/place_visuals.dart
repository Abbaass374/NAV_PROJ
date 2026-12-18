import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/list_items.dart';
import 'campus_models.dart';

/// The icon tile shown next to a place in lists. Food places use the orange
/// pin, as on the Home screen; rooms use the door icon.
IconTile placeTile(Place place) => switch (place) {
  Place(category: PlaceCategory.food) => const IconTile(
    AppIcon.pin,
    color: AppColors.orange,
  ),
  Place(kind: PlaceKind.room) => const IconTile(AppIcon.door),
  _ => const IconTile(AppIcon.building),
};

extension PlaceText on BuildContext {
  /// "Library · 3 min" / "مكتبة، ٣ دقائق".
  String placeSubtitle(Place place) =>
      joinParts([place.category.label.of(this), minutesText(place.minutes)]);

  /// "Academic Building · 3 min".
  String placeTypeLine(Place place) =>
      joinParts([place.typeLabel.of(this), minutesText(place.minutes)]);
}
