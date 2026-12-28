import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../shared/widgets/vilio_widgets.dart';
import 'auth_actions.dart';
import 'auth_components.dart';
import 'auth_validators.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({required this.actions, super.key});

  final AuthActions actions;

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  bool _loading = false;
  bool _googleLoading = false;
  String? _message;

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    final result = await widget.actions.register(
      firstName: _firstName.text.trim(),
      lastName: _lastName.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _message = result.message ??
          (result.isSuccess
              ? 'Your request was completed.'
              : 'We could not create your account. Please try again.');
    });
    if (result.isSuccess) {
      context.go('/email-verification?email=${Uri.encodeQueryComponent(_email.text.trim())}');
    }
  }

  Future<void> _google() async {
    if (_googleLoading || _loading) return;
    setState(() {
      _googleLoading = true;
      _message = null;
    });
    final result = await widget.actions.signInWithGoogle();
    if (!mounted) return;
    setState(() {
      _googleLoading = false;
      _message = result.message ?? 'Google registration is not available yet.';
    });
    if (result.isSuccess) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenLayout(
      showBackButton: true,
      onBack: () => context.pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AuthBrandHeader(
            title: 'Create Account',
            subtitle: 'Join Vilio and discover books worth reading.',
          ),
          const SizedBox(height: VilioSpacing.block),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VilioTextField(
                  label: 'First Name',
                  hint: 'Enter your first name',
                  controller: _firstName,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) => validateRequired(value, 'First name'),
                  enabled: !_loading && !_googleLoading,
                ),
                const SizedBox(height: VilioSpacing.lg),
                VilioTextField(
                  label: 'Last Name',
                  hint: 'Enter your last name',
                  controller: _lastName,
                  textCapitalization: TextCapitalization.words,
                  validator: (value) => validateRequired(value, 'Last name'),
                  enabled: !_loading && !_googleLoading,
                ),
                const SizedBox(height: VilioSpacing.lg),
                VilioTextField(
                  label: 'Email Address',
                  hint: 'Enter your email address',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: validateEmail,
                  enabled: !_loading && !_googleLoading,
                ),
                const SizedBox(height: VilioSpacing.lg),
                VilioPasswordField(
                  label: 'Password',
                  controller: _password,
                  validator: (value) => validateRequired(value, 'Password'),
                  enabled: !_loading && !_googleLoading,
                ),
                const SizedBox(height: VilioSpacing.lg),
                VilioPasswordField(
                  label: 'Confirm Password',
                  controller: _confirmation,
                  validator: (value) =>
                      validatePasswordConfirmation(value, _password.text),
                  enabled: !_loading && !_googleLoading,
                ),
                const SizedBox(height: VilioSpacing.xs),
                Text(
                  'Use the password requirements shown by Vilio. Do not reuse a password from another account.',
                  style: VilioTypography.textTheme.bodySmall,
                ),
                if (_message != null) ...[
                  const SizedBox(height: VilioSpacing.lg),
                  AuthInlineMessage(message: _message!),
                ],
                const SizedBox(height: VilioSpacing.lg),
                VilioPrimaryButton(
                  label: 'Create Account',
                  onPressed: _loading || _googleLoading ? null : _register,
                  isLoading: _loading,
                ),
              ],
            ),
          ),
          const SizedBox(height: VilioSpacing.section),
          const AuthOrDivider(),
          const SizedBox(height: VilioSpacing.section),
          AuthGoogleButton(onPressed: _google, isLoading: _googleLoading),
          const SizedBox(height: VilioSpacing.lg),
          AuthFooterLink(
            prompt: 'Already have an account?',
            label: 'Log In',
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
