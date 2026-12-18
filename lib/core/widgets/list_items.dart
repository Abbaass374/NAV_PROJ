import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';
import 'app_icon.dart';

/// "Icon tile / …": 38×38, radius 9, 22px line icon.
class IconTile extends StatelessWidget {
  const IconTile(
    this.icon, {
    super.key,
    this.background = AppColors.subtle,
    this.color = AppColors.navy,
  });

  final AppIcon icon;
  final Color background;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(9),
      ),
      alignment: Alignment.center,
      child: AppIconView(icon, size: 22, color: color),
    );
  }
}

/// Green circle with a white check ("Selected entrance", "Verified visit").
class CheckBadge extends StatelessWidget {
  const CheckBadge({super.key, this.size = 22, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      child: Container(
        width: size,
        height: size,
        decoration: const BoxDecoration(
          color: AppColors.success,
          shape: BoxShape.circle,
        ),
        alignment: Alignment.center,
        child: AppIconView(
          AppIcon.check,
          size: size * 0.64,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// "List row / Default | Selected" and its variants (search result, settings
/// row, visit card): a white rounded card with a leading tile, a title, an
/// optional subtitle and a trailing chevron.
class AppListRow extends StatelessWidget {
  const AppListRow({
    super.key,
    required this.leading,
    required this.title,
    this.titleStyle,
    this.secondary,
    this.subtitle,
    this.trailing,
    this.selected = false,
    this.onTap,
    this.minHeight = 60,
    this.radius = 10,
    this.startPadding = 10,
    this.gap = 11,
  });

  final Widget leading;
  final String title;
  final TextStyle? titleStyle;

  /// Extra line between title and subtitle (Arabic name on search results).
  final Widget? secondary;
  final String? subtitle;

  /// Defaults to a chevron. Pass `SizedBox.shrink()` for none.
  final Widget? trailing;
  final bool selected;
  final VoidCallback? onTap;
  final double minHeight;
  final double radius;
  final double startPadding;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: selected
          ? const BorderSide(color: AppColors.orange)
          : BorderSide.none,
    );
    return Semantics(
      selected: selected,
      button: onTap != null,
      child: Material(
        color: selected ? AppColors.selectedSurface : AppColors.surface,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: startPadding,
                end: 14,
                top: 8,
                bottom: 8,
              ),
              child: Row(
                children: [
                  leading,
                  SizedBox(width: gap),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: titleStyle ?? type.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (secondary != null) ...[
                          const SizedBox(height: 2),
                          secondary!,
                        ],
                        if (subtitle != null) ...[
                          SizedBox(height: secondary != null ? 4 : 2),
                          Text(
                            subtitle!,
                            style: type.caption.copyWith(
                              color: AppColors.muted,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  trailing ??
                      const AppIconView(
                        AppIcon.chevron,
                        size: 14,
                        color: AppColors.muted,
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "Field / Select": title, current value and a chevron. 68 tall, radius 8.
class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final String title;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final type = AppTypography.of(context);
    return Semantics(
      button: true,
      child: Material(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 68),
            padding: const EdgeInsetsDirectional.fromSTEB(12, 10, 14, 10),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: type.label),
                      const SizedBox(height: 5),
                      Text(
                        value,
                        style: type.small.copyWith(color: AppColors.muted),
                      ),
                    ],
                  ),
                ),
                Opacity(
                  opacity: onTap == null ? 0.4 : 1,
                  child: const AppIconView(
                    AppIcon.chevron,
                    size: 14,
                    color: AppColors.muted,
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
