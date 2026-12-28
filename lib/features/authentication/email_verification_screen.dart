import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../shared/widgets/vilio_widgets.dart';
import 'auth_actions.dart';
import 'auth_components.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    required this.actions,
    required this.email,
    super.key,
  });

  final AuthActions actions;
  final String email;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _loading = false;
  String? _message;
  bool _success = false;

  String get _maskedEmail {
    final parts = widget.email.split('@');
    if (parts.length != 2 || parts.first.isEmpty) return widget.email;
    final local = parts.first;
    final masked = local.length < 3
        ? '${local[0]}***'
        : '${local.substring(0, 2)}***';
    return '$masked@${parts.last}';
  }

  Future<void> _resend() async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    final result = await widget.actions.resendVerification(email: widget.email);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _success = result.isSuccess;
      _message = result.message ??
          (result.isSuccess
              ? 'A new verification email has been requested. The previous link is no longer valid.'
              : 'We could not resend the verification email. Please try again.');
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenLayout(
      showBackButton: true,
      onBack: () => context.go('/login'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: VilioSpacing.block),
          const Icon(
            Icons.mark_email_read_outlined,
            size: 72,
            color: VilioColors.primary,
          ),
          const SizedBox(height: VilioSpacing.section),
          const AuthBrandHeader(
            title: 'Verify Your Email',
            subtitle: "We've sent a verification link to your email address. Open the email and follow the link to activate your Vilio account.",
            compact: true,
          ),
          const SizedBox(height: VilioSpacing.lg),
          Text(
            _maskedEmail,
            textAlign: TextAlign.center,
            style: VilioTypography.textTheme.titleMedium,
          ),
          const SizedBox(height: VilioSpacing.section),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(VilioSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What to do next'),
                  SizedBox(height: VilioSpacing.sm),
                  Text('1. Open your email application.'),
                  Text('2. Find the verification email from Vilio.'),
                  Text('3. Open the verification link.'),
                  Text('4. Return to Vilio after verification.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: VilioSpacing.lg),
          const AuthInlineMessage(
            message: 'The verification link expires after 10 minutes.',
            isSuccess: true,
          ),
          if (_message != null) ...[
            const SizedBox(height: VilioSpacing.lg),
            AuthInlineMessage(message: _message!, isSuccess: _success),
          ],
          const SizedBox(height: VilioSpacing.section),
          VilioPrimaryButton(
            label: 'Resend Verification Email',
            onPressed: _loading ? null : _resend,
            isLoading: _loading,
          ),
          const SizedBox(height: VilioSpacing.md),
          VilioTextButton(
            label: 'Back to Login',
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
