import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';

class AuthScreenLayout extends StatelessWidget {
  const AuthScreenLayout({
    required this.child,
    super.key,
    this.showBackButton = false,
    this.onBack,
  });

  final Widget child;
  final bool showBackButton;
  final VoidCallback? onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VilioColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      VilioSpacing.page,
                      VilioSpacing.lg,
                      VilioSpacing.page,
                      VilioSpacing.block,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (showBackButton)
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              tooltip: 'Back',
                              onPressed: onBack ?? () => Navigator.maybePop(context),
                              icon: const Icon(Icons.arrow_back),
                            ),
                          ),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AuthBrandHeader extends StatelessWidget {
  const AuthBrandHeader({
    required this.title,
    required this.subtitle,
    super.key,
    this.compact = false,
  });

  final String title;
  final String subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: compact ? 48 : 56,
          height: compact ? 48 : 56,
          decoration: const BoxDecoration(
            color: VilioColors.primarySoft,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.menu_book_rounded,
            color: VilioColors.primary,
            size: 28,
          ),
        ),
        const SizedBox(height: VilioSpacing.xs),
        Text(
          'Vilio',
          style: VilioTypography.textTheme.titleLarge?.copyWith(
            color: VilioColors.primary,
            fontWeight: VilioTypography.semiBold,
          ),
        ),
        SizedBox(height: compact ? VilioSpacing.section : VilioSpacing.block),
        Text(
          title,
          textAlign: TextAlign.center,
          style: VilioTypography.textTheme.headlineMedium,
        ),
        const SizedBox(height: VilioSpacing.xs),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: VilioTypography.textTheme.bodyMedium?.copyWith(
            color: VilioColors.textMuted,
          ),
        ),
      ],
    );
  }
}

class AuthInlineMessage extends StatelessWidget {
  const AuthInlineMessage({
    required this.message,
    super.key,
    this.isSuccess = false,
  });

  final String message;
  final bool isSuccess;

  @override
  Widget build(BuildContext context) {
    final color = isSuccess ? VilioColors.success : VilioColors.error;
    final background = isSuccess
        ? VilioColors.successSoft
        : VilioColors.error.withValues(alpha: 0.08);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(VilioSpacing.lg),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(VilioRadius.control),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isSuccess ? Icons.check_circle_outline : Icons.error_outline,
            color: color,
            size: VilioIconSize.md,
          ),
          const SizedBox(width: VilioSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: VilioTypography.textTheme.bodySmall?.copyWith(
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthGoogleButton extends StatelessWidget {
  const AuthGoogleButton({
    required this.onPressed,
    super.key,
    this.isLoading = false,
  });

  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isLoading ? null : onPressed,
      style: OutlinedButton.styleFrom(
        minimumSize: const Size.fromHeight(VilioSizes.controlHeight),
        foregroundColor: VilioColors.text,
        side: const BorderSide(color: VilioColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VilioRadius.control),
        ),
      ),
      child: isLoading
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'G',
                  style: VilioTypography.textTheme.titleLarge?.copyWith(
                    color: const Color(0xFF4285F4),
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: VilioSpacing.md),
                const Text('Continue with Google'),
              ],
            ),
    );
  }
}

class AuthOrDivider extends StatelessWidget {
  const AuthOrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: VilioSpacing.lg),
          child: Text(
            'OR',
            style: VilioTypography.textTheme.labelSmall?.copyWith(
              color: VilioColors.textMuted,
            ),
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}

class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    required this.prompt,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String prompt;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(prompt, style: VilioTypography.textTheme.bodySmall),
        TextButton(
          onPressed: onPressed,
          child: Text(label),
        ),
      ],
    );
  }
}
