import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// "Chip / Default | Active": 30 tall, radius 11, Micro label.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final foreground = selected ? Colors.white : AppColors.navy;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? AppColors.orange : AppColors.subtle,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: Container(
            height: 30,
            constraints: const BoxConstraints(minWidth: 52),
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 12, color: foreground),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: AppTypography.of(
                    context,
                  ).micro.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A row of single-select filter chips that wraps onto a second line.
class ChipGroup<T> extends StatelessWidget {
  const ChipGroup({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<ChipOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      runSpacing: 9,
      children: [
        for (final o in options)
          AppChip(
            label: o.label,
            icon: o.icon,
            selected: o.value == selected,
            onTap: () => onSelected(o.value),
          ),
      ],
    );
  }
}

class ChipOption<T> {
  const ChipOption(this.value, this.label, {this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// "Chip / Verified": green tint with a check mark.
class VerifiedChip extends StatelessWidget {
  const VerifiedChip({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 27,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: AppColors.successTint,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '✓ $label',
            style: AppTypography.of(context).micro.copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
