import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/gen/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_icon.dart';
import 'campus_map.dart';
import 'place_photo.dart';

/// Goes back, or to Home when the screen was opened directly (deep link,
/// QR code) and there is nothing to go back to.
void goBackOrHome(BuildContext context) {
  if (context.canPop()) {
    context.pop();
  } else {
    context.go('/home');
  }
}

/// The bare back chevron used on onboarding screens.
class PlainBackButton extends StatelessWidget {
  const PlainBackButton({
    super.key,
    this.onPressed,
    this.color = AppColors.navy,
  });

  final VoidCallback? onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed ?? () => goBackOrHome(context),
      tooltip: AppLocalizations.of(context).back,
      icon: AppIconView(AppIcon.back, size: 20, color: color),
      style: IconButton.styleFrom(
        minimumSize: const Size(44, 44),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
    );
  }
}

/// White circular back button that sits on top of photos.
class CircleBackButton extends StatelessWidget {
  const CircleBackButton({super.key, this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return MapRoundButton(
      size: 35,
      semanticLabel: AppLocalizations.of(context).back,
      onTap: onPressed ?? () => goBackOrHome(context),
      child: const AppIconView(AppIcon.back, size: 20),
    );
  }
}

/// Equal-width text tabs with an orange underline under the active one
/// (Overview / Entrances / Hours, Directory / Details).
class UnderlineTabs extends StatelessWidget {
  const UnderlineTabs({
    super.key,
    required this.labels,
    required this.index,
    required this.onChanged,
  });

  final List<String> labels;
  final int index;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    return DecoratedBox(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Semantics(
                selected: i == index,
                button: true,
                child: InkWell(
                  onTap: () => onChanged(i),
                  child: Container(
                    padding: const EdgeInsets.only(top: 4, bottom: 9),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: i == index
                              ? AppColors.orange
                              : Colors.transparent,
                          width: 2,
                        ),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      labels[i],
                      style: type.label.copyWith(
                        color: i == index ? AppColors.orange : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Layout shared by the place and building screens: a photo header, a
/// rounded sheet that overlaps it, and an optional button pinned below.
class PhotoSheetScaffold extends StatelessWidget {
  const PhotoSheetScaffold({
    super.key,
    required this.photoSeed,
    required this.children,
    this.bottomAction,
  });

  final String photoSeed;
  final List<Widget> children;
  final Widget? bottomAction;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final photoHeight = top + 132;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: photoHeight + 12,
              child: PlacePhoto(seed: photoSeed),
            ),
            SingleChildScrollView(
              padding: EdgeInsets.only(top: photoHeight - 4),
              child: Container(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.sizeOf(context).height - photoHeight,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ),
            PositionedDirectional(
              top: top + 11,
              start: 19,
              child: const CircleBackButton(),
            ),
          ],
        ),
        bottomNavigationBar: bottomAction == null
            ? null
            : SafeArea(
                minimum: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: bottomAction,
                ),
              ),
      ),
    );
  }
}

class AppTabItem {
  const AppTabItem(this.icon, this.label);

  final AppIcon icon;
  final String label;
}

/// The white bottom tab bar ("Navigation / … / Default | Active").
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  final List<AppTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    return Material(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                for (var i = 0; i < items.length; i++)
                  Expanded(
                    child: Semantics(
                      selected: i == currentIndex,
                      button: true,
                      child: InkResponse(
                        onTap: () => onTap(i),
                        radius: 36,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AppIconView(
                              items[i].icon,
                              size: 20,
                              color: i == currentIndex
                                  ? AppColors.orange
                                  : AppColors.muted,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              items[i].label,
                              style: type.micro.copyWith(
                                color: i == currentIndex
                                    ? AppColors.orange
                                    : AppColors.muted,
                                height: 1.2,
                              ),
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
    );
  }
}

/// A bottom sheet listing options, with a check next to the current one.
Future<T?> showOptionsSheet<T>(
  BuildContext context, {
  required String title,
  required List<(T, String)> options,
  T? selected,
}) {
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      final type = AppTypography.of(context);
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.7,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                child: Text(title, style: type.heading),
              ),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  itemCount: options.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final (value, label) = options[i];
                    final isSelected = value == selected;
                    return Material(
                      color: isSelected
                          ? AppColors.selectedSurface
                          : AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: isSelected
                            ? const BorderSide(color: AppColors.orange)
                            : BorderSide.none,
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: () => Navigator.of(context).pop(value),
                        child: Container(
                          constraints: const BoxConstraints(minHeight: 52),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Row(
                            children: [
                              Expanded(child: Text(label, style: type.label)),
                              if (isSelected)
                                const AppIconView(
                                  AppIcon.check,
                                  size: 18,
                                  color: AppColors.orange,
                                ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
