import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Standard Vilio surface for grouping related content.
class VilioCard extends StatelessWidget {
  const VilioCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(VilioSpacing.xxl),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = Card(
      child: Padding(padding: padding, child: child),
    );
    if (onTap == null) return content;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(VilioRadius.card),
      child: content,
    );
  }
}

/// Section heading with an optional action.
class VilioSectionHeader extends StatelessWidget {
  const VilioSectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
      if (actionLabel != null && onAction != null)
        TextButton(onPressed: onAction, child: Text(actionLabel!)),
    ],
  );
}

/// Compact metric card for dashboard summaries.
class VilioStatCard extends StatelessWidget {
  const VilioStatCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.supportingText,
  });

  final String label;
  final String value;
  final IconData? icon;
  final String? supportingText;

  @override
  Widget build(BuildContext context) => VilioCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
            if (icon != null)
              Icon(icon, size: VilioIconSize.md, color: VilioColors.textMuted),
          ],
        ),
        const SizedBox(height: VilioSpacing.sm),
        Text(value, style: Theme.of(context).textTheme.headlineSmall),
        if (supportingText != null) ...[
          const SizedBox(height: VilioSpacing.xs),
          Text(supportingText!, style: Theme.of(context).textTheme.bodySmall),
        ],
      ],
    ),
  );
}
