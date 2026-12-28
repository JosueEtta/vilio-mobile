import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

enum AuthBannerKind { error, info, success }

/// Message box above a form, with an optional action such as Retry.
class AuthBanner extends StatelessWidget {
  const AuthBanner({
    required this.message,
    this.kind = AuthBannerKind.error,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String message;
  final AuthBannerKind kind;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final (border, background, foreground, icon) = switch (kind) {
      AuthBannerKind.error => (
        VilioColors.error,
        VilioColors.surface,
        VilioColors.error,
        Icons.error_outline,
      ),
      AuthBannerKind.info => (
        VilioColors.border,
        VilioColors.surfaceMuted,
        VilioColors.textMuted,
        Icons.info_outline,
      ),
      AuthBannerKind.success => (
        VilioColors.primary,
        VilioColors.successSoft,
        VilioColors.success,
        Icons.check_circle_outline,
      ),
    };

    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        margin: const EdgeInsets.only(bottom: VilioSpacing.xxl),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: background,
          border: Border.all(color: border),
          borderRadius: BorderRadius.circular(VilioRadius.control),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: VilioIconSize.md, color: foreground),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: VilioTypography.textTheme.bodyMedium?.copyWith(
                  color: VilioColors.text,
                ),
              ),
            ),
            if (actionLabel != null)
              TextButton(
                onPressed: onAction,
                style: TextButton.styleFrom(foregroundColor: foreground),
                child: Text(actionLabel!),
              ),
          ],
        ),
      ),
    );
  }
}
