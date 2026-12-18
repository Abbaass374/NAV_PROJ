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
    this.loading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;

  /// Optional brand mark pinned to the start edge (Google / Apple).
  final Widget? leading;

  /// Shows a spinner in place of the label and ignores taps, while the
  /// action it started is running.
  final bool loading;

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
    // A loading button keeps its full colour; it just can't be tapped.
    final enabled = onPressed != null || loading;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: border == null ? BorderSide.none : BorderSide(color: border),
    );

    return Semantics(
      button: true,
      enabled: enabled && !loading,
      label: loading ? label : null,
      child: Opacity(
        opacity: enabled ? 1 : 0.5,
        child: Material(
          color: background,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: loading ? null : onPressed,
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
                  if (loading)
                    SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: foreground,
                      ),
                    )
                  else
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
