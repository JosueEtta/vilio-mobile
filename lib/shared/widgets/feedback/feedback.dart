import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Progress indicator with an optional explanatory message.
class VilioLoadingIndicator extends StatelessWidget {
  const VilioLoadingIndicator({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircularProgressIndicator(
          color: VilioColors.primary,
          semanticsLabel: 'Loading',
        ),
        if (message != null) ...[
          const SizedBox(height: VilioSpacing.lg),
          Text(message!, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ],
    ),
  );
}

/// Message shown when a screen has no content to display.
class VilioEmptyState extends StatelessWidget {
  const VilioEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(VilioSpacing.block),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: VilioIconSize.xxl, color: VilioColors.textMuted),
          const SizedBox(height: VilioSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: VilioSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: VilioColors.textMuted),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(height: VilioSpacing.lg),
            FilledButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    ),
  );
}

/// Error message with an optional retry callback.
class VilioErrorState extends StatelessWidget {
  const VilioErrorState({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(VilioSpacing.block),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.error_outline,
            size: VilioIconSize.xxl,
            color: VilioColors.error,
          ),
          const SizedBox(height: VilioSpacing.lg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: VilioSpacing.xs),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: VilioColors.textMuted),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: VilioSpacing.lg),
            OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ],
      ),
    ),
  );
}

/// Returns true when the user confirms the action.
Future<bool> showVilioConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: VilioColors.error,
                  foregroundColor: VilioColors.onError,
                )
              : null,
          onPressed: () => Navigator.pop(dialogContext, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
