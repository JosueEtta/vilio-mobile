import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_layout.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({
    required this.repository,
    required this.onSignedIn,
    required this.onCreateAccount,
    required this.onForgotPassword,
    required this.onResendVerification,
    super.key,
  });

  final AuthRepository repository;
  final VoidCallback onSignedIn;
  final VoidCallback onCreateAccount;
  final VoidCallback onForgotPassword;
  final VoidCallback onResendVerification;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  AuthStatus? _status;
  bool _loading = false;
  bool _usedGoogle = false;
  int _lockSeconds = 0;
  Timer? _lockTimer;

  @override
  void dispose() {
    _lockTimer?.cancel();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit({required bool google}) async {
    if (_loading) return;
    if (!google && (_lockSeconds > 0 || !_formKey.currentState!.validate())) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _usedGoogle = google;
      _status = null;
    });

    AuthResult result;
    try {
      result = await (google
          ? widget.repository.continueWithGoogle()
          : widget.repository.login(
              email: _email.text.trim(),
              password: _password.text,
            ));
    } catch (_) {
      result = const AuthResult(AuthStatus.failure);
    }
    if (!mounted) return;

    setState(() {
      _loading = false;
      _status = result.status;
    });
    if (result.status == AuthStatus.success) widget.onSignedIn();
    if (result.status == AuthStatus.lockedOut) {
      _startLock(result.retryAfter ?? const Duration(minutes: 1));
    }
  }

  void _startLock(Duration duration) {
    _lockTimer?.cancel();
    setState(() => _lockSeconds = (duration.inMilliseconds / 1000).ceil());
    _lockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (--_lockSeconds <= 0) {
          timer.cancel();
          _status = null;
        }
      });
    });
  }

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Enter your email address.';
    final valid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    return valid ? null : 'Enter a valid email address.';
  }

  Widget? _banner() {
    void retry() => _submit(google: _usedGoogle);

    return switch (_status) {
      null => null,
      AuthStatus.lockedOut when _lockSeconds == 0 => null,
      AuthStatus.lockedOut => AuthBanner(
        message:
            'Too many sign-in attempts. Please wait before trying again. '
            'You can try again in $_lockSeconds s.',
      ),
      AuthStatus.success => const AuthBanner(
        kind: AuthBannerKind.success,
        message: 'Welcome back. Taking you to Home…',
      ),
      AuthStatus.invalidCredentials => const AuthBanner(
        message: 'The email or password is incorrect.',
      ),
      AuthStatus.unverified => AuthBanner(
        kind: AuthBannerKind.info,
        message:
            "Your email isn't verified yet. "
            'Check your inbox for the verification link.',
        actionLabel: 'Resend',
        onAction: widget.onResendVerification,
      ),
      AuthStatus.inactive => const AuthBanner(
        message: "This account isn't available right now.",
      ),
      AuthStatus.cancelled => const AuthBanner(
        kind: AuthBannerKind.info,
        message:
            'Google sign-in was cancelled. '
            'You can try again or use your email.',
      ),
      AuthStatus.accountExists => const AuthBanner(
        kind: AuthBannerKind.info,
        message:
            'An account with this email already exists. '
            'Log in with your password to link your Google account.',
      ),
      AuthStatus.networkError => AuthBanner(
        message: "We couldn't connect. Check your connection and try again.",
        actionLabel: 'Retry',
        onAction: retry,
      ),
      _ => AuthBanner(
        message: _usedGoogle
            ? "We couldn't continue with Google. Please try again."
            : "We couldn't log you in. Please try again.",
        actionLabel: 'Retry',
        onAction: retry,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner();

    return AuthLayout(
      title: 'Welcome back',
      subtitle: 'Sign in to continue your reading journey.',
      children: [
        ?banner,
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VilioTextField(
                  label: 'Email',
                  controller: _email,
                  enabled: !_loading,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: _validateEmail,
                ),
                const SizedBox(height: 14),
                VilioPasswordField(
                  label: 'Password',
                  controller: _password,
                  enabled: !_loading,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  onSubmitted: (_) => _submit(google: false),
                  validator: (value) =>
                      (value ?? '').isEmpty ? 'Enter your password.' : null,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerRight,
          child: VilioTextButton(
            label: 'Forgot password?',
            onPressed: _loading ? null : widget.onForgotPassword,
          ),
        ),
        const SizedBox(height: VilioSpacing.lg),
        VilioLoadingButton(
          label: 'Log In',
          loadingLabel: 'Signing in…',
          isLoading: _loading && !_usedGoogle,
          onPressed: _loading || _lockSeconds > 0
              ? null
              : () => _submit(google: false),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 18),
          child: Row(
            children: [
              Expanded(child: Divider(color: VilioColors.border)),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'or',
                  style: TextStyle(fontSize: 13, color: VilioColors.textMuted),
                ),
              ),
              Expanded(child: Divider(color: VilioColors.border)),
            ],
          ),
        ),
        VilioOutlinedButton(
          leading: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset('assets/icons/google.png', width: 20, height: 20),
              if (_loading && _usedGoogle) ...[
                const SizedBox(width: 12),
                const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
              ],
            ],
          ),
          label: _loading && _usedGoogle
              ? 'Connecting to Google…'
              : 'Continue with Google',
          onPressed: _loading ? null : () => _submit(google: true),
        ),
        const SizedBox(height: VilioSpacing.page),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              "Don't have an account?",
              style: TextStyle(fontSize: 14, color: VilioColors.textMuted),
            ),
            VilioTextButton(
              label: 'Create Account',
              onPressed: _loading ? null : widget.onCreateAccount,
            ),
          ],
        ),
      ],
    );
  }
}
