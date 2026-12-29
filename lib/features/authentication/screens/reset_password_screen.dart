import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_layout.dart';
import '../widgets/auth_result.dart';
import '../widgets/password_requirements.dart';

/// Never receives or shows the reset token.
class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({
    required this.repository,
    required this.onLogIn,
    required this.onRequestNewLink,
    this.linkStatus,
    super.key,
  });

  final AuthRepository repository;
  final VoidCallback onLogIn;
  final VoidCallback onRequestNewLink;

  /// Set when the link is already known to be bad.
  final AuthStatus? linkStatus;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  late AuthStatus? _status = widget.linkStatus;
  bool _saving = false;

  @override
  void dispose() {
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _reset() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _status = null;
    });
    AuthStatus status;
    try {
      status = (await widget.repository.resetPassword(_password.text)).status;
    } catch (_) {
      status = AuthStatus.failure;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      _status = status;
    });
  }

  Widget _result(
    String title,
    String message, {
    IconData icon = Icons.priority_high,
    Color background = VilioColors.surfaceMuted,
    Color foreground = VilioColors.text,
    bool success = false,
    bool outlined = false,
  }) => AuthLayout(
    title: 'Reset Password',
    subtitle: 'Create a new password for your Vilio account.',
    children: [
      const SizedBox(height: 34),
      AuthResultMessage(
        icon: icon,
        background: background,
        foreground: foreground,
        outlined: outlined,
        title: title,
        message: message,
      ),
      if (success)
        VilioPrimaryButton(
          label: 'Continue to Login',
          onPressed: widget.onLogIn,
        )
      else ...[
        VilioPrimaryButton(
          label: 'Request a new reset link',
          onPressed: widget.onRequestNewLink,
        ),
        const SizedBox(height: 6),
        VilioTextButton(label: 'Back to Login', onPressed: widget.onLogIn),
      ],
    ],
  );

  @override
  Widget build(BuildContext context) => switch (_status) {
    AuthStatus.success => _result(
      'Password Reset Successful',
      'Your password has been updated. You can now log in using your new '
          'password.',
      success: true,
      icon: Icons.check,
      background: VilioColors.primarySoft,
      foreground: VilioColors.primary,
    ),
    AuthStatus.invalidLink => _result(
      'Invalid reset link',
      "This password reset link isn't valid. Request a new link to continue.",
      background: VilioColors.surface,
      foreground: VilioColors.error,
      outlined: true,
    ),
    AuthStatus.expiredLink => _result(
      'Reset link expired',
      'This password reset link has expired. Request a new link to continue.',
      icon: Icons.schedule,
    ),
    AuthStatus.usedLink => _result(
      'Link already used',
      'This password reset link has already been used. Request a new link if '
          'you still need to reset your password.',
      icon: Icons.check,
    ),
    _ => _form(),
  };

  Widget _form() => AuthLayout(
    title: 'Reset Password',
    subtitle: 'Create a new password for your Vilio account.',
    children: [
      if (_status != null)
        AuthBanner(
          message: _status == AuthStatus.networkError
              ? "We couldn't connect. Check your connection and try again."
              : "We couldn't reset your password. Please try again.",
          actionLabel: 'Retry',
          onAction: _reset,
        ),
      Form(
        key: _formKey,
        child: Column(
          children: [
            VilioPasswordField(
              label: 'New password',
              controller: _password,
              enabled: !_saving,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.newPassword],
              onChanged: (_) => setState(() {}),
              validator: (v) {
                if ((v ?? '').isEmpty) return 'Enter a new password.';
                return passwordRules(v!).every((r) => r.$2)
                    ? null
                    : 'Your password must be at least 8 characters long.';
              },
            ),
            const SizedBox(height: 14),
            VilioPasswordField(
              label: 'Confirm new password',
              controller: _confirm,
              enabled: !_saving,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _reset(),
              validator: (v) {
                if ((v ?? '').isEmpty) return 'Confirm your new password.';
                return v == _password.text ? null : "Passwords don't match.";
              },
            ),
          ],
        ),
      ),
      const SizedBox(height: 10),
      PasswordRequirements(password: _password.text),
      const SizedBox(height: 14),
      VilioLoadingButton(
        label: 'Reset Password',
        loadingLabel: 'Resetting…',
        isLoading: _saving,
        onPressed: _reset,
      ),
    ],
  );
}
