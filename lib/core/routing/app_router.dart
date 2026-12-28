import 'package:flutter/foundation.dart';
import 'package:go_router/go_router.dart';
// Use material_ui as the project's Material component library.
import 'package:material_ui/material_ui.dart';

import '../../features/authentication/data/auth_repository.dart';
import '../../features/authentication/data/mock_auth_repository.dart';
import '../../features/authentication/screens/email_verification_screen.dart';
import '../../features/authentication/screens/forgot_password_screen.dart';
import '../../features/authentication/screens/reset_password_screen.dart';
import '../../features/authentication/screens/login_screen.dart';
import '../../features/authentication/screens/registration_screen.dart';
import '../../features/splash/splash_screen.dart';
import '../../shared/widgets/vilio_widgets.dart';

/// Application route paths.
abstract final class AppRoutes {
  static const splash = '/splash';
  static const home = '/home';
  static const explore = '/explore';
  static const library = '/library';
  static const account = '/account';
  static const sampleModal = '/sample-modal';
  static const protectedExample = '/protected-example';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const verifyEmail = '/verify-email';
  static const resetPassword = '/reset-password';

  static const bookDetails = 'book/:bookId';
}

/// Creates the application router with an injectable authentication state.
///
/// The real authentication feature can provide its signed-in state later.
GoRouter createAppRouter({
  required ValueListenable<bool> isAuthenticated,
  VoidCallback? onSignedIn,
  AuthRepository? authRepository,
}) {
  final repository = authRepository ?? MockAuthRepository();
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  final homeNavigatorKey = GlobalKey<NavigatorState>();
  final exploreNavigatorKey = GlobalKey<NavigatorState>();
  final libraryNavigatorKey = GlobalKey<NavigatorState>();
  final accountNavigatorKey = GlobalKey<NavigatorState>();

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: AppRoutes.splash,
    refreshListenable: isAuthenticated,
    redirect: (context, state) {
      final isProtectedRoute =
          state.matchedLocation == AppRoutes.protectedExample;

      if (isProtectedRoute && !isAuthenticated.value) {
        return AppRoutes.login;
      }

      return null;
    },
    routes: [
      // Startup screen. It checks the current authentication state before routing.
      GoRoute(
        path: AppRoutes.splash,
        builder: (context, state) {
          return SplashScreen(
            checkAuthentication: () async => isAuthenticated.value,
          );
        },
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return VilioNavigationShell(navigationShell: navigationShell);
        },
        branches: [
          // Home branch.
          StatefulShellBranch(
            navigatorKey: homeNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.home,
                builder: (context, state) {
                  return const _PlaceholderScreen(title: 'Home');
                },
              ),
            ],
          ),

          // Explore branch.
          StatefulShellBranch(
            navigatorKey: exploreNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.explore,
                builder: (context, state) {
                  return const _PlaceholderScreen(title: 'Explore');
                },
                routes: [
                  GoRoute(
                    path: AppRoutes.bookDetails,
                    builder: (context, state) {
                      final bookId = state.pathParameters['bookId']!;

                      return _PlaceholderScreen(title: 'Book Details: $bookId');
                    },
                  ),
                ],
              ),
            ],
          ),

          // Library branch.
          StatefulShellBranch(
            navigatorKey: libraryNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.library,
                builder: (context, state) {
                  return const _PlaceholderScreen(title: 'Library');
                },
              ),
            ],
          ),

          // Account branch.
          StatefulShellBranch(
            navigatorKey: accountNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.account,
                builder: (context, state) {
                  return const _PlaceholderScreen(title: 'Account');
                },
              ),
            ],
          ),
        ],
      ),
      // A root-level modal route displayed above the active navigation branch.
      GoRoute(
        path: AppRoutes.sampleModal,
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) {
          return CustomTransitionPage<void>(
            key: state.pageKey,
            opaque: false,
            barrierDismissible: true,
            barrierColor: Colors.black54,
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) {
                  return FadeTransition(opacity: animation, child: child);
                },
            child: Center(
              child: AlertDialog(
                title: const Text('Modal example'),
                content: const Text('This is an example modal route.'),
                actions: [
                  TextButton(
                    onPressed: () => context.pop(),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      // Temporary route used to verify the future authentication guard.
      GoRoute(
        path: AppRoutes.protectedExample,
        builder: (context, state) {
          return const _PlaceholderScreen(title: 'Protected example');
        },
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => LoginScreen(
          repository: repository,
          onSignedIn: () {
            onSignedIn?.call();
            context.go(AppRoutes.home);
          },
          onCreateAccount: () => context.push(AppRoutes.register),
          onForgotPassword: () => context.push(AppRoutes.forgotPassword),
          onResendVerification: () => context.push(AppRoutes.verifyEmail),
        ),
      ),
      GoRoute(
        path: AppRoutes.register,
        builder: (context, state) => RegistrationScreen(
          repository: repository,
          onRegistered: (email) =>
              context.go(AppRoutes.verifyEmail, extra: email),
          onSignedIn: () {
            onSignedIn?.call();
            context.go(AppRoutes.home);
          },
          onLogIn: () => context.go(AppRoutes.login),
        ),
      ),
      GoRoute(
        path: AppRoutes.verifyEmail,
        builder: (context, state) => EmailVerificationScreen(
          repository: repository,
          email: state.extra as String?,
          // Preview only, for example /verify-email?state=expired
          link: VerificationLink.values
              .asNameMap()[state.uri.queryParameters['state']],
          onLogIn: () => context.go(AppRoutes.login),
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => ForgotPasswordScreen(
          repository: repository,
          onLogIn: () => context.go(AppRoutes.login),
        ),
      ),
      GoRoute(
        path: AppRoutes.resetPassword,
        builder: (context, state) => ResetPasswordScreen(
          repository: repository,
          // Preview only, for example /reset-password?state=expiredLink
          linkStatus: AuthStatus.values
              .asNameMap()[state.uri.queryParameters['state']],
          onLogIn: () => context.go(AppRoutes.login),
          onRequestNewLink: () => context.go(AppRoutes.forgotPassword),
        ),
      ),
    ],
    errorBuilder: (context, state) {
      return const _PlaceholderScreen(title: 'Page not found');
    },
  );
}

/// Authentication state placeholder until the authentication feature is added.
final ValueNotifier<bool> appAuthenticationState = ValueNotifier<bool>(false);

/// Shared application router.
final GoRouter appRouter = createAppRouter(
  isAuthenticated: appAuthenticationState,
  onSignedIn: () => appAuthenticationState.value = true,
);

/// Main application shell containing the bottom navigation.
class VilioNavigationShell extends StatelessWidget {
  const VilioNavigationShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: VilioBottomNavigation(
        currentIndex: navigationShell.currentIndex,
        onDestinationSelected: (index) {
          navigationShell.goBranch(index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: 'Library',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Account',
          ),
        ],
      ),
    );
  }
}

/// Temporary screen used until the actual feature screens are implemented.
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: VilioAppBar(title: title),
      body: Center(child: Text(title)),
    );
  }
}
