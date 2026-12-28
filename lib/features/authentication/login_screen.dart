import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../shared/widgets/vilio_widgets.dart';
import 'auth_actions.dart';
import 'auth_components.dart';
import 'auth_validators.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.actions, super.key});

  final AuthActions actions;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _googleLoading = false;
  String? _message;
  bool _success = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() {
      _loading = true;
      _message = null;
    });
    final result = await widget.actions.login(
      email: _email.text.trim(),
      password: _password.text,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _message = result.message ?? _loginMessage(result.status);
      _success = result.isSuccess;
    });
    if (result.isSuccess) {
      context.go('/home');
    }
  }

  String _loginMessage(AuthActionStatus status) => switch (status) {
    AuthActionStatus.invalidCredentials => 'Email or password is incorrect.',
    AuthActionStatus.accountNotVerified => 'Please verify your email before logging in.',
    AuthActionStatus.accountInactive => 'This account is currently unavailable.',
    AuthActionStatus.rateLimited => 'Too many attempts. Please wait one minute and try again.',
    _ => 'We could not sign you in. Please try again.',
  };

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
      _message = result.message ?? 'Google sign-in is not available yet.';
      _success = result.isSuccess;
    });
    if (result.isSuccess) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenLayout(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: VilioSpacing.block),
          const AuthBrandHeader(
            title: 'Welcome Back',
            subtitle: 'Sign in to continue your reading journey.',
          ),
          const SizedBox(height: VilioSpacing.block),
          Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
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
                Align(
                  alignment: Alignment.centerRight,
                  child: VilioTextButton(
                    label: 'Forgot Password?',
                    onPressed: () => context.push('/forgot-password'),
                  ),
                ),
                if (_message != null) ...[
                  AuthInlineMessage(message: _message!, isSuccess: _success),
                  const SizedBox(height: VilioSpacing.lg),
                ],
                VilioPrimaryButton(
                  label: 'Log In',
                  onPressed: _loading || _googleLoading ? null : _login,
                  isLoading: _loading,
                ),
              ],
            ),
          ),
          const SizedBox(height: VilioSpacing.section),
          const AuthOrDivider(),
          const SizedBox(height: VilioSpacing.section),
          AuthGoogleButton(
            onPressed: _google,
            isLoading: _googleLoading,
          ),
          const SizedBox(height: VilioSpacing.block),
          AuthFooterLink(
            prompt: "Don't have an account?",
            label: 'Create Account',
            onPressed: () => context.push('/register'),
          ),
        ],
      ),
    );
  }
}
