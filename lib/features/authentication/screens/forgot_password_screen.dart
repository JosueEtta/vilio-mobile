import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_header_page.dart';
import '../widgets/auth_result.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    required this.repository,
    required this.onLogIn,
    super.key,
  });

  final AuthRepository repository;
  final VoidCallback onLogIn;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  AuthStatus? _error;
  bool _sending = false;
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || !_formKey.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    AuthStatus status;
    try {
      status = (await widget.repository.sendResetLink(_email.text.trim()))
          .status;
    } catch (_) {
      status = AuthStatus.failure;
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      // Every other answer looks the same, so accounts are never revealed.
      if (status == AuthStatus.networkError || status == AuthStatus.failure) {
        _error = status;
      } else {
        _sent = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) => AuthHeaderPage(
    title: 'Forgot Password',
    onBack: widget.onLogIn,
    children: _sent
        ? [
            const SizedBox(height: 40),
            const AuthResultMessage(
              icon: Icons.mail_outline,
              background: VilioColors.primarySoft,
              foreground: VilioColors.primary,
              title: 'Check your email',
              message:
                  'If an account exists with this email address, you\'ll '
                  'receive instructions to reset your password.',
            ),
            VilioPrimaryButton(
              label: 'Back to Login',
              onPressed: widget.onLogIn,
            ),
          ]
        : [
            const Text(
              'Enter the email address associated with your Vilio account. '
              "We'll send you instructions to reset your password.",
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: VilioColors.textMuted,
              ),
            ),
            const SizedBox(height: 18),
            if (_error != null)
              AuthBanner(
                message: _error == AuthStatus.networkError
                    ? "We couldn't connect. Check your connection and try again."
                    : "We couldn't send the reset email. Please try again.",
                actionLabel: 'Retry',
                onAction: _send,
              ),
            Form(
              key: _formKey,
              child: VilioTextField(
                label: 'Email',
                controller: _email,
                enabled: !_sending,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.email],
                onSubmitted: (_) => _send(),
                validator: (v) {
                  final email = v?.trim() ?? '';
                  if (email.isEmpty) return 'Enter your email address.';
                  return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)
                      ? null
                      : 'Enter a valid email address.';
                },
              ),
            ),
            const SizedBox(height: 14),
            VilioLoadingButton(
              label: 'Send Reset Link',
              loadingLabel: 'Sending…',
              isLoading: _sending,
              onPressed: _send,
            ),
            const SizedBox(height: 8),
            VilioTextButton(label: 'Back to Login', onPressed: widget.onLogIn),
          ],
  );
}
