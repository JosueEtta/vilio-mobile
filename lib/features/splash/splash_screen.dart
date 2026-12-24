import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../shared/widgets/vilio_widgets.dart';

/// Startup screen. Shows the branding while the sign-in status is checked,
/// then leaves for Home or the sign-in screen.
class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.checkAuthentication, super.key});

  /// Resolves to `true` when the user is signed in.
  final Future<bool> Function() checkAuthentication;

  static const illustrationAsset = 'assets/images/vilio_splash.png';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _homeRoute = '/home';
  static const _signInRoute = '/sign-in-placeholder';
  static const _pulseDuration = Duration(milliseconds: 900);
  static const _minimumDuration = Duration(milliseconds: 2600);
  static const _linkDelay = Duration(milliseconds: 3400);
  static const _linkFade = Duration(milliseconds: 300);
  static const _authTimeout = Duration(seconds: 8);

  late final AnimationController _pulse;
  late final Timer _minimumTimer;
  late final Timer _linkTimer;
  late final Timer _timeoutTimer;

  /// `null` until the authentication check has an answer.
  bool? _isSignedIn;
  bool _minimumElapsed = false;
  bool _showLink = false;
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();

    _pulse = AnimationController(vsync: this, duration: _pulseDuration)
      ..repeat(reverse: true);

    _minimumTimer = Timer(_minimumDuration, () {
      _minimumElapsed = true;
      _navigateIfReady();
    });

    _linkTimer = Timer(_linkDelay, () {
      if (!mounted || _hasNavigated) return;
      setState(() => _showLink = true);
    });

    _timeoutTimer = Timer(
      _authTimeout,
      () => _goOnce(_signInRoute),
    );

    // Authentication is checked asynchronously while the splash UI animates.
    unawaited(_checkAuthentication());
  }

  Future<void> _checkAuthentication() async {
    try {
      final signedIn = await widget.checkAuthentication();
      if (!mounted || _hasNavigated) return;

      _timeoutTimer.cancel();
      _isSignedIn = signedIn;
      _navigateIfReady();
    } catch (error) {
      debugPrint('Authentication check failed: $error');
      if (!mounted || _hasNavigated) return;

      // Treat a failed check as signed out, but respect the minimum duration.
      _timeoutTimer.cancel();
      _isSignedIn = false;
      _navigateIfReady();
    }
  }

  String get _destination => _isSignedIn == true
      ? _homeRoute
      : _signInRoute;

  void _navigateIfReady() {
    if (_minimumElapsed && _isSignedIn != null) {
      _goOnce(_destination);
    }
  }

  /// The only place that navigates, so the first call wins.
  void _goOnce(String route) {
    if (_hasNavigated || !mounted) return;

    _hasNavigated = true;
    _cancelTimers();
    context.go(route);
  }

  void _cancelTimers() {
    _minimumTimer.cancel();
    _linkTimer.cancel();
    _timeoutTimer.cancel();
  }

  @override
  void dispose() {
    _cancelTimers();
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = VilioTypography.textTheme;

    return Scaffold(
      backgroundColor: VilioColors.background,
      body: SafeArea(
        // Centres the content, and lets it scroll on very short screens.
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
                minHeight: constraints.maxHeight,
              ),
              child: Padding(
                // Matches the illustration's upward offset in the prototype.
                padding: const EdgeInsets.only(bottom: VilioSpacing.page),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth < 340
                            ? constraints.maxWidth
                            : 340,
                      ),
                      child: Image.asset(
                        SplashScreen.illustrationAsset,
                        width: double.infinity,
                        semanticLabel:
                            'Vilio on a phone, surrounded by books and plants',
                      ),
                    ),
                    const SizedBox(height: VilioSpacing.page),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VilioSpacing.block,
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Welcome to Vilio',
                            textAlign: TextAlign.center,
                            style: textTheme.headlineMedium?.copyWith(
                              fontSize: 26,
                              height: VilioTypography.lineTight,
                            ),
                          ),
                          const SizedBox(height: VilioSpacing.sm),
                          Text(
                            'Discover books worth spending time with.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              fontSize: VilioTypography.size15,
                              height: VilioTypography.lineBody,
                              color: VilioColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: VilioSpacing.section),
                    AnimatedBuilder(
                      animation: _pulse,
                      builder: (context, child) {
                        final scale = 0.96 + (_pulse.value * 0.08);

                        return Transform.scale(
                          scale: scale,
                          child: child,
                        );
                      },
                      child: Semantics(
                        label: 'Vilio is loading',
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const SizedBox(
                              width: 40,
                              height: 40,
                              child: CustomPaint(
                                painter: _VilioLogoIconPainter(),
                              ),
                            ),
                            const SizedBox(width: VilioSpacing.sm),
                            Text(
                              'Vilio',
                              style: textTheme.titleLarge?.copyWith(
                                color: VilioColors.primary,
                                fontWeight: VilioTypography.semiBold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: VilioSpacing.md),
                    // Keeps its space while hidden, so nothing jumps.
                    Visibility(
                      visible: _showLink,
                      maintainSize: true,
                      maintainAnimation: true,
                      maintainState: true,
                      child: AnimatedOpacity(
                        opacity: _showLink ? 1 : 0,
                        duration: _linkFade,
                        child: VilioTextButton(
                          label: 'Tap to continue',
                          onPressed: () => _goOnce(_destination),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


/// Draws the Vilio app icon using the same shapes and colours as
/// assets/icons/vilio-green-app-icon.svg.
class _VilioLogoIconPainter extends CustomPainter {
  const _VilioLogoIconPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 512;

    canvas.save();
    canvas.scale(scale);

    final backgroundPaint = Paint()..color = const Color(0xFF218653);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(0, 0, 512, 512),
        const Radius.circular(112),
      ),
      backgroundPaint,
    );

    canvas.save();
    canvas.translate(228, 228);
    canvas.scale(3);

    final leftPage = Path()
      ..moveTo(12, 28)
      ..quadraticBezierTo(35, 21, 58, 36)
      ..lineTo(58, 91)
      ..quadraticBezierTo(35, 77, 12, 82)
      ..close();
    canvas.drawPath(leftPage, Paint()..color = const Color(0xFFFFFFFF));

    final rightPage = Path()
      ..moveTo(108, 28)
      ..quadraticBezierTo(85, 21, 62, 36)
      ..lineTo(62, 91)
      ..quadraticBezierTo(85, 77, 108, 82)
      ..close();
    canvas.drawPath(rightPage, Paint()..color = const Color(0xFFBFE5CF));

    final bookOutline = Path()
      ..moveTo(6, 89)
      ..quadraticBezierTo(34, 85, 60, 99)
      ..quadraticBezierTo(86, 85, 114, 89);
    canvas.drawPath(
      bookOutline,
      Paint()
        ..color = const Color(0xFFE5F4EA)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    canvas.restore();
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _VilioLogoIconPainter oldDelegate) => false;
}
