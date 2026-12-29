import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme.dart';
import '../../shared/widgets/vilio_widgets.dart';

/// Startup screen. Checks the current sign-in status, then leaves for Home
/// or Login immediately. A failed check offers a retry instead of silently
/// treating the user as signed out.
class SplashScreen extends StatefulWidget {
  const SplashScreen({required this.checkAuthentication, super.key});

  /// Resolves to `true` when the user is signed in.
  final Future<bool> Function() checkAuthentication;

  static const illustrationAsset = 'assets/images/vilio_splash.png';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  static const _homeRoute = '/home';
  static const _signInRoute = '/login';
  static const _authTimeout = Duration(seconds: 8);

  Timer? _authenticationTimeoutTimer;
  bool _checking = true;
  bool _hasNavigated = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    unawaited(_checkAuthentication());
  }

  Future<void> _checkAuthentication() async {
    if (!mounted || _hasNavigated) return;

    _authenticationTimeoutTimer?.cancel();
    setState(() {
      _checking = true;
      _errorMessage = null;
    });

    final timeout = Completer<bool>();
    _authenticationTimeoutTimer = Timer(
      _authTimeout,
      () => timeout.completeError(
        TimeoutException('Authentication check timed out.', _authTimeout),
      ),
    );

    try {
      final signedIn = await Future.any<bool>([
        widget.checkAuthentication(),
        timeout.future,
      ]);
      if (!mounted || _hasNavigated) return;

      _hasNavigated = true;
      context.go(signedIn ? _homeRoute : _signInRoute);
    } catch (error) {
      debugPrint('Authentication check failed: $error');
      if (!mounted || _hasNavigated) return;

      setState(() {
        _checking = false;
        _errorMessage =
            'We could not check your sign-in status. Please try again.';
      });
    } finally {
      _authenticationTimeoutTimer?.cancel();
      _authenticationTimeoutTimer = null;
    }
  }

  @override
  void dispose() {
    _authenticationTimeoutTimer?.cancel();
    _authenticationTimeoutTimer = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = VilioTypography.textTheme;

    return Scaffold(
      backgroundColor: VilioColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minWidth: constraints.maxWidth,
                minHeight: constraints.maxHeight,
              ),
              child: Padding(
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
                    if (_checking)
                      const SizedBox(
                        width: 38,
                        height: 38,
                        child: CircularProgressIndicator(
                          strokeWidth: 3,
                          semanticsLabel: 'Checking sign-in status',
                        ),
                      )
                    else ...[
                      Text(
                        _errorMessage!,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: VilioColors.error,
                        ),
                      ),
                      const SizedBox(height: VilioSpacing.md),
                      VilioPrimaryButton(
                        label: 'Try again',
                        onPressed: _checkAuthentication,
                      ),
                    ],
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
