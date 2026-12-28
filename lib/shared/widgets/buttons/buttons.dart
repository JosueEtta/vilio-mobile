import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

RoundedRectangleBorder _shape() => RoundedRectangleBorder(
  borderRadius: BorderRadius.circular(VilioRadius.control),
);

/// Label with an optional icon or a loading spinner.
class _Content extends StatelessWidget {
  const _Content(this.label, this.icon, this.isLoading, [this.loadingLabel]);

  final String label;
  final IconData? icon;
  final bool isLoading;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      final spinner = SizedBox.square(
        dimension: VilioIconSize.md,
        child: CircularProgressIndicator(
          strokeWidth: VilioElevation.focusWidth,
          semanticsLabel: '$label, loading',
        ),
      );
      if (loadingLabel == null) return spinner;
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          spinner,
          const SizedBox(width: VilioSpacing.md),
          Flexible(child: Text(loadingLabel!)),
        ],
      );
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: VilioIconSize.md),
          const SizedBox(width: VilioSpacing.md),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}

/// Filled green call to action. A null [onPressed] disables it.
class VilioPrimaryButton extends StatelessWidget {
  const VilioPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.loadingLabel,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final String? loadingLabel;

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: isLoading ? null : onPressed,
    style: FilledButton.styleFrom(
      backgroundColor: VilioColors.primary,
      foregroundColor: VilioColors.onPrimary,
      disabledBackgroundColor: VilioColors.disabled,
      disabledForegroundColor: VilioColors.textMuted,
      minimumSize: const Size(64, VilioSizes.controlHeight),
      shape: _shape(),
    ),
    child: _Content(label, icon, isLoading, loadingLabel),
  );
}

/// Primary button driven by a loading flag.
class VilioLoadingButton extends VilioPrimaryButton {
  const VilioLoadingButton({
    super.key,
    required super.label,
    required super.onPressed,
    required super.isLoading,
    super.loadingLabel,
    super.icon,
  });
}

/// Bordered button with a neutral look by default.
class VilioOutlinedButton extends StatelessWidget {
  const VilioOutlinedButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.leading,
    this.foreground = VilioColors.text,
    this.borderColor = VilioColors.border,
  });

  final String label;

  /// Image shown before the label, such as a brand logo.
  final Widget? leading;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Use [VilioColors.error] with a matching border for destructive actions.
  final Color foreground;
  final Color borderColor;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    onPressed: onPressed,
    style: OutlinedButton.styleFrom(
      foregroundColor: foreground,
      side: BorderSide(color: borderColor),
      minimumSize: const Size(64, VilioSizes.controlHeight),
      shape: _shape(),
    ),
    child: leading == null
        ? _Content(label, icon, false)
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              leading!,
              const SizedBox(width: 12),
              Flexible(child: Text(label)),
            ],
          ),
  );
}

/// The prototype's green-bordered button.
class VilioSecondaryButton extends VilioOutlinedButton {
  const VilioSecondaryButton({
    super.key,
    required super.label,
    required super.onPressed,
    super.icon,
  }) : super(foreground: VilioColors.primary, borderColor: VilioColors.primary);
}

/// Borderless green text action.
class VilioTextButton extends StatelessWidget {
  const VilioTextButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: VilioColors.primary,
      minimumSize: const Size.square(VilioSizes.touchTarget),
      textStyle: VilioTypography.textTheme.labelMedium,
    ),
    child: Text(label),
  );
}

/// Square bordered icon button.
class VilioIconButton extends StatelessWidget {
  const VilioIconButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;

  /// Accessibility label and tooltip.
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      fixedSize: const Size.square(VilioSizes.touchTarget),
      side: const BorderSide(color: VilioColors.border),
      shape: _shape(),
    ),
  );
}
