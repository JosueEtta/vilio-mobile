import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';
import '../data/auth_repository.dart';
import '../widgets/auth_banner.dart';

/// What opening the emailed link led to.
enum VerificationLink { success, expired, invalid, used }

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({
    required this.repository,
    required this.onLogIn,
    this.email,
    this.link,
    super.key,
  });

  final AuthRepository repository;
  final VoidCallback onLogIn;
  final String? email;

  /// Null while still waiting for the person to open the link.
  final VerificationLink? link;

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  late VerificationLink? _link = widget.link;
  AuthStatus? _status;
  bool _sending = false;

  String? get _maskedEmail {
    final email = widget.email;
    if (email == null) return null;
    final at = email.indexOf('@');
    return at > 1 ? '${email[0]}•••••${email.substring(at)}' : email;
  }

  Future<void> _resend() async {
    if (_sending) return;
    setState(() {
      _sending = true;
      _status = null;
    });
    AuthStatus status;
    try {
      final result = await widget.repository.resendVerification(
        widget.email ?? '',
      );
      status = result.status;
    } catch (_) {
      status = AuthStatus.failure;
    }
    if (!mounted) return;
    setState(() {
      _sending = false;
      _status = status;
      if (status == AuthStatus.success) _link = null;
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: VilioColors.background,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                VilioIconButton(
                  icon: Icons.arrow_back,
                  label: 'Back to Login',
                  onPressed: widget.onLogIn,
                ),
                const Expanded(
                  child: Text(
                    'Verify Email',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: VilioSizes.touchTarget),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _link == null ? _waiting() : _result(_link!),
              ),
            ),
          ),
        ],
      ),
    ),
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
      "We've sent a verification link to your email address. Open the email "
      'and follow the link to activate your Vilio account.',
      15,
    ),
    if (_maskedEmail case final masked?)
      Center(
        child: Container(
          margin: const EdgeInsets.only(top: 12),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: VilioColors.surfaceMuted,
            borderRadius: BorderRadius.circular(VilioRadius.control),
          ),
          child: Text(
            masked,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ),
      ),
    const SizedBox(height: 18),
    if (_status == AuthStatus.success)
      const AuthBanner(
        kind: AuthBannerKind.success,
        message:
            'A new verification link has been sent. '
            'The previous link no longer works.',
      )
    else if (_status != null)
      AuthBanner(
        message: _status == AuthStatus.networkError
            ? "We couldn't connect. Check your connection and try again."
            : "We couldn't send a new verification email. Please try again.",
        actionLabel: 'Retry',
        onAction: _resend,
      ),
    for (final (index, step) in const [
      'Open your email application.',
      'Find the verification email from Vilio.',
      'Open the verification link.',
      'Return to Vilio after verification.',
    ].indexed)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: VilioColors.primarySoft,
              foregroundColor: VilioColors.success,
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(step, style: const TextStyle(fontSize: 14))),
          ],
        ),
      ),
    Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: VilioColors.surfaceMuted,
        borderRadius: BorderRadius.circular(VilioRadius.control),
      ),
      child: const Row(
        children: [
          Icon(Icons.schedule, size: 20, color: VilioColors.textMuted),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'The verification link expires after 10 minutes. You '
              "can't log in with this account until your email is verified.",
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: VilioColors.textMuted,
              ),
            ),
          ),
        ],
      ),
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
        'This link is no longer valid because more than 10 minutes have '
            'passed. Request a new verification email to continue.',
        Icons.schedule,
        VilioColors.surfaceMuted,
        VilioColors.text,
      ),
      VerificationLink.invalid => (
        'Invalid verification link',
        "We couldn't verify your email with this link. Request a new "
            'verification email to continue.',
        Icons.priority_high,
        VilioColors.surface,
        VilioColors.error,
      ),
      VerificationLink.used => (
        'Link already used',
        'This verification link has already been used. If your email is '
            'verified, you can log in.',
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
