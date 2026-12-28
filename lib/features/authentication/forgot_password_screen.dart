import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../shared/widgets/vilio_widgets.dart';
import 'auth_actions.dart';
import 'auth_components.dart';
import 'auth_validators.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({required this.actions, super.key});

  final AuthActions actions;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;
  bool _requested = false;
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate() || _loading) return;
    setState(() {
      _loading = true;
      _message = null;
      _requested = false;
    });
    final result = await widget.actions.requestPasswordReset(
      email: _email.text.trim(),
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _requested = result.isSuccess;
      _message = result.message ??
          (result.isSuccess
              ? "If an account exists with this email address, you'll receive instructions to reset your password."
              : 'We could not process your request. Please try again.');
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthScreenLayout(
      showBackButton: true,
      onBack: () => context.pop(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: VilioSpacing.block),
          const AuthBrandHeader(
            title: 'Forgot Password',
            subtitle: "Enter the email address associated with your Vilio account. We'll send you instructions to reset your password.",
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
                  enabled: !_loading,
                ),
                if (_message != null) ...[
                  const SizedBox(height: VilioSpacing.lg),
                  AuthInlineMessage(message: _message!, isSuccess: _requested),
                ],
                const SizedBox(height: VilioSpacing.section),
                VilioPrimaryButton(
                  label: 'Send Reset Link',
                  onPressed: _loading ? null : _send,
                  isLoading: _loading,
                ),
              ],
            ),
          ),
          const SizedBox(height: VilioSpacing.lg),
          VilioTextButton(
            label: 'Back to Login',
            onPressed: () => context.go('/login'),
          ),
        ],
      ),
    );
  }
}
