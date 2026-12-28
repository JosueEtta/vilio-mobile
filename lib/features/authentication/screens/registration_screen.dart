import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_layout.dart';
import '../widgets/google_sign_in_section.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({
    required this.repository,
    required this.onRegistered,
    required this.onSignedIn,
    required this.onLogIn,
    super.key,
  });

  final AuthRepository repository;
  final ValueChanged<String> onRegistered;
  final VoidCallback onSignedIn;
  final VoidCallback onLogIn;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _last = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  AuthStatus? _status;
  bool _loading = false;
  bool _google = false;

  @override
  void dispose() {
    for (final c in [_first, _last, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The prototype's password requirements.
  List<(String, bool)> get _rules => [
    ('At least 8 characters', _password.text.length >= 8),
    ('At least one letter', _password.text.contains(RegExp('[A-Za-z]'))),
    ('At least one number', _password.text.contains(RegExp('[0-9]'))),
  ];

  Future<void> _submit({required bool google}) async {
    if (_loading || (!google && !_formKey.currentState!.validate())) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _google = google;
      _status = null;
    });
    AuthStatus status;
    try {
      final result = await (google
          ? widget.repository.continueWithGoogle()
          : widget.repository.register(
              firstName: _first.text.trim(),
              lastName: _last.text.trim(),
              email: _email.text.trim(),
              password: _password.text,
            ));
      status = result.status;
    } catch (_) {
      status = AuthStatus.failure;
    }
    if (!mounted) return;
    setState(() {
      _loading = false;
      _status = status;
    });
    if (status == AuthStatus.success && !google) {
      widget.onRegistered(_email.text.trim());
    }
  }

  String? _required(String? value, String message) =>
      (value ?? '').trim().isEmpty ? message : null;

  Widget? _banner() => switch (_status) {
    null || AuthStatus.success || AuthStatus.emailTaken => null,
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
    final status => AuthBanner(
      message: status == AuthStatus.networkError
          ? "We couldn't connect. Check your connection and try again."
          : _google
          ? "We couldn't continue with Google. Please try again."
          : "We couldn't create your account. Please try again.",
      actionLabel: 'Retry',
      onAction: () => _submit(google: _google),
    ),
  };

  Widget _field(Widget child) =>
      Padding(padding: const EdgeInsets.only(bottom: 14), child: child);

  Widget _name(
    String label,
    TextEditingController c,
    String hint,
    String error,
  ) => _field(
    VilioTextField(
      label: label,
      controller: c,
      enabled: !_loading,
      textInputAction: TextInputAction.next,
      autofillHints: [hint],
      validator: (v) => _required(v, error),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_google && _status == AuthStatus.success) {
      return AuthLayout(
        title: 'Account created',
        subtitle:
            'Your account was created with Google and your email is '
            'already verified.',
        children: [
          VilioPrimaryButton(
            label: 'Continue to Vilio',
            onPressed: widget.onSignedIn,
          ),
        ],
      );
    }

    return AuthLayout(
      title: 'Create Account',
      subtitle: 'Create your account and start exploring books on Vilio.',
      children: [
        ?_banner(),
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _name(
                  'First name',
                  _first,
                  AutofillHints.givenName,
                  'Enter your first name.',
                ),
                _name(
                  'Last name',
                  _last,
                  AutofillHints.familyName,
                  'Enter your last name.',
                ),
                _field(
                  VilioTextField(
                    label: 'Email',
                    controller: _email,
                    enabled: !_loading,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    errorText: _status == AuthStatus.emailTaken
                        ? 'An account with this email already exists. '
                              'Email addresses are not case-sensitive.'
                        : null,
                    onChanged: (_) {
                      if (_status == AuthStatus.emailTaken) {
                        setState(() => _status = null);
                      }
                    },
                    validator: (v) {
                      final email = v?.trim() ?? '';
                      if (email.isEmpty) return 'Enter your email address.';
                      return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                              .hasMatch(email)
                          ? null
                          : 'Enter a valid email address.';
                    },
                  ),
                ),
                _field(
                  VilioPasswordField(
                    label: 'Password',
                    controller: _password,
                    enabled: !_loading,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    onChanged: (_) => setState(() {}),
                    validator: (v) {
                      if ((v ?? '').isEmpty) return 'Create a password.';
                      return _rules.every((r) => r.$2)
                          ? null
                          : "Your password doesn't meet all the requirements.";
                    },
                  ),
                ),
                _field(
                  VilioPasswordField(
                    label: 'Confirm password',
                    controller: _confirm,
                    enabled: !_loading,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(google: false),
                    validator: (v) {
                      if ((v ?? '').isEmpty) return 'Confirm your password.';
                      return v == _password.text
                          ? null
                          : "Passwords don't match.";
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
        const Text(
          'Password requirements',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        ),
        for (final (text, met) in _rules)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(
              children: [
                Icon(
                  met ? Icons.check_circle : Icons.circle_outlined,
                  size: 18,
                  color: met ? VilioColors.primary : VilioColors.border,
                  semanticLabel: met ? 'Met' : 'Not met',
                ),
                const SizedBox(width: 8),
                Text(
                  text,
                  style: const TextStyle(
                    fontSize: 13,
                    color: VilioColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        VilioLoadingButton(
          label: 'Create Account',
          loadingLabel: 'Creating account…',
          isLoading: _loading && !_google,
          onPressed: _loading ? null : () => _submit(google: false),
        ),
        GoogleSignInSection(
          busy: _loading && _google,
          onPressed: _loading ? null : () => _submit(google: true),
        ),
        const SizedBox(height: VilioSpacing.page),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Already have an account?',
              style: TextStyle(fontSize: 14, color: VilioColors.textMuted),
            ),
            VilioTextButton(
              label: 'Log In',
              onPressed: _loading ? null : widget.onLogIn,
            ),
          ],
        ),
      ],
    );
  }
}
