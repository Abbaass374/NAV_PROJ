import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, dark, white }

/// "Button / Primary | Secondary | Dark | White" from the UI kit:
/// 52 tall, radius 12, Semi Bold 15 label centred.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.leading,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Optional brand mark pinned to the start edge (Google / Apple).
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final (background, foreground, border) = switch (variant) {
      AppButtonVariant.primary => (AppColors.orange, Colors.white, null),
      AppButtonVariant.secondary => (
        AppColors.background,
        AppColors.navy,
        AppColors.border,
      ),
      AppButtonVariant.dark => (AppColors.buttonDark, Colors.white, null),
      AppButtonVariant.white => (AppColors.surface, AppColors.navy, null),
    };
    final enabled = onPressed != null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: border == null ? BorderSide.none : BorderSide(color: border),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          color: background,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onPressed,
            child: SizedBox(
              height: 52,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (leading != null)
                    PositionedDirectional(
                      start: 21,
                      child: ExcludeSemantics(child: leading!),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 52),
                    child: Text(
                      label,
                      style: AppTypography.of(
                        context,
                      ).button.copyWith(color: foreground),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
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
