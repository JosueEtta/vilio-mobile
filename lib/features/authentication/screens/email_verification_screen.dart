import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_banner.dart';
import '../widgets/auth_header_page.dart';

enum VerificationLink { success, expired, invalid, used }

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    required this.repository,
    required this.onLogIn,
    this.email,
    this.link,
    this.token,
    super.key,
  });

  final AuthRepository repository;
  final VoidCallback onLogIn;
  final String? email;
  final VerificationLink? link;
  final String? token;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  late VerificationLink? _link = widget.link;
  AuthStatus? _status;
  bool _sending = false;
  bool _verifying = false;

  String _maskedEmail(String email) {
    final atIndex = email.indexOf('@');
    if (atIndex <= 0) return email;
    return '${email.substring(0, 1)}•••••${email.substring(atIndex)}';
  }

  @override
  void initState() {
    super.initState();
    if (widget.token != null && widget.token!.isNotEmpty) {
      _verifyToken();
    }
  }

  Future<void> _verifyToken() async {
    if (_verifying) return;
    setState(() => _verifying = true);
    final result = await widget.repository.verifyEmail(widget.token!);
    if (!mounted) return;
    setState(() {
      _verifying = false;
      _status = result.status;
      _link = result.status == AuthStatus.success
          ? VerificationLink.success
          : result.status == AuthStatus.networkError
          ? null
          : VerificationLink.invalid;
    });
  }

  Future<void> _resend() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _status = null;
    });
    final result = await widget.repository.resendVerification(
      widget.email ?? '',
    );
    if (!mounted) return;
    setState(() {
      _sending = false;
      _status = result.status;
      if (result.status == AuthStatus.success) _link = null;
    });
  }

  @override
  Widget build(BuildContext context) => AuthHeaderPage(
    title: 'Verify Email',
    onBack: widget.onLogIn,
    children: _verifying
        ? [
            const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 16),
            const Text('Verifying your email…'),
          ]
        : _link == null
        ? _waiting()
        : _result(_link!),
  );

  Widget _badge(
    IconData icon,
    Color background,
    Color foreground, {
    BoxBorder? border,
    double radius = 36,
  }) => Center(
    child: Container(
      width: 72,
      height: 72,
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: background,
        border: border,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(icon, size: 32, color: foreground),
    ),
  );

  Widget _heading(String title, double size) => Text(
    title,
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: size, fontWeight: FontWeight.w600),
  );
  Widget _muted(String text, double size) => Text(
    text,
    textAlign: TextAlign.center,
    style: TextStyle(fontSize: size, height: 1.5, color: VilioColors.textMuted),
  );

  List<Widget> _waiting() => [
    _badge(
      Icons.mail_outline,
      VilioColors.primarySoft,
      VilioColors.primary,
      radius: 22,
    ),
    _heading('Verify Your Email', 24),
    const SizedBox(height: 10),
    _muted(
      "We've sent a verification link to your email address. Open the email and follow the link to activate your Vilio account.",
      15,
    ),
    if (widget.email != null) ...[
      const SizedBox(height: 8),
      Text(
        _maskedEmail(widget.email!),
        textAlign: TextAlign.center,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ],
    const SizedBox(height: 18),
    if (_status == AuthStatus.success)
      const AuthBanner(
        kind: AuthBannerKind.success,
        message: 'A new verification link has been sent. The previous link no longer works.',
      )
    else if (_status != null)
      AuthBanner(
        message: _status == AuthStatus.networkError
            ? "We couldn't connect. Check your connection and try again."
            : "We couldn't send a new verification email. Please try again.",
        actionLabel: 'Retry',
        onAction: _resend,
      ),
    const SizedBox(height: 18),
    VilioOutlinedButton(
      label: _sending ? 'Sending…' : 'Resend Verification Email',
      onPressed: _sending ? null : _resend,
    ),
    const SizedBox(height: 6),
    VilioTextButton(label: 'Back to Login', onPressed: widget.onLogIn),
  ];

  List<Widget> _result(VerificationLink link) {
    final (title, text, icon, background, foreground) = switch (link) {
      VerificationLink.success => (
        'Email Verified Successfully',
        'Your Vilio account is now active. You can log in and continue.',
        Icons.check,
        VilioColors.primarySoft,
        VilioColors.primary,
      ),
      VerificationLink.expired => (
        'Verification link expired',
        'This link is no longer valid. Request a new verification email to continue.',
        Icons.schedule,
        VilioColors.surfaceMuted,
        VilioColors.text,
      ),
      VerificationLink.invalid => (
        'Invalid verification link',
        "We couldn't verify your email with this link. Request a new verification email to continue.",
        Icons.priority_high,
        VilioColors.surface,
        VilioColors.error,
      ),
      VerificationLink.used => (
        'Link already used',
        'This verification link has already been used. If your email is verified, you can log in.',
        Icons.check,
        VilioColors.surfaceMuted,
        VilioColors.text,
      ),
    };
    final canLogIn =
        link == VerificationLink.success || link == VerificationLink.used;
    return [
      const SizedBox(height: 56),
      _badge(
        icon,
        background,
        foreground,
        border: link == VerificationLink.invalid
            ? Border.all(color: VilioColors.error, width: 2)
            : null,
      ),
      _heading(title, 22),
      const SizedBox(height: 8),
      _muted(text, 14),
      const SizedBox(height: 24),
      if (canLogIn)
        VilioPrimaryButton(
          label: 'Continue to Login',
          onPressed: widget.onLogIn,
        )
      else
        VilioLoadingButton(
          label: 'Request a new verification email',
          loadingLabel: 'Sending…',
          isLoading: _sending,
          onPressed: _resend,
        ),
    ];
  }
}
