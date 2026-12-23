import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Pill chip with selected and unselected states.
class VilioChip extends StatelessWidget {
  const VilioChip({
    super.key,
    required this.label,
    this.selected = false,
    this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: onTap != null,
    selected: selected,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        height: VilioSizes.touchTarget,
        child: Center(
          widthFactor: 1,
          child: Container(
            height: 38,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: selected ? VilioColors.primary : VilioColors.surface,
              border: Border.all(
                color: selected ? VilioColors.primary : VilioColors.border,
              ),
              borderRadius: BorderRadius.circular(VilioRadius.pill),
            ),
            child: Center(
              widthFactor: 1,
              child: Text(
                label,
                style: VilioTypography.textTheme.labelMedium?.copyWith(
                  color: selected ? VilioColors.onPrimary : VilioColors.text,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

/// Chip that toggles a filter.
class VilioFilterChip extends VilioChip {
  const VilioFilterChip({
    super.key,
    required super.label,
    required super.selected,
    required super.onTap,
  });
}

/// Chip that picks a category.
class VilioCategoryChip extends VilioChip {
  const VilioCategoryChip({
    super.key,
    required super.label,
    super.selected,
    super.onTap,
  });
}

/// Small icon and text status line.
class VilioStatusChip extends StatelessWidget {
  const VilioStatusChip({
    super.key,
    required this.label,
    this.icon,
    this.positive = false,
  });

  final String label;
  final IconData? icon;
  final bool positive;

  @override
  Widget build(BuildContext context) {
    final color = positive ? VilioColors.success : VilioColors.textMuted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: VilioIconSize.xs, color: color),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(
            label,
            style: VilioTypography.textTheme.labelSmall?.copyWith(
              color: color,
              fontSize: VilioTypography.size12,
            ),
          ),
        ),
      ],
    );
  }
}
