import 'package:go_router/go_router.dart';
// Use material_ui as the project's Material component library.
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/vilio_widgets.dart';

/// Application route paths.
abstract final class AppRoutes {
  static const home = '/home';
  static const explore = '/explore';
  static const library = '/library';
  static const account = '/account';
  static const sampleModal = '/sample-modal';

  static const bookDetails = 'book/:bookId';
}

/// Navigator keys for the application and its navigation branches.
final _rootNavigatorKey = GlobalKey<NavigatorState>();

final _homeNavigatorKey = GlobalKey<NavigatorState>();
final _exploreNavigatorKey = GlobalKey<NavigatorState>();
final _libraryNavigatorKey = GlobalKey<NavigatorState>();
final _accountNavigatorKey = GlobalKey<NavigatorState>();

/// Main application router.
final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: AppRoutes.home,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return VilioNavigationShell(navigationShell: navigationShell);
      },
      branches: [
        // Home branch.
        StatefulShellBranch(
          navigatorKey: _homeNavigatorKey,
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
          navigatorKey: _exploreNavigatorKey,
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
          navigatorKey: _libraryNavigatorKey,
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
          navigatorKey: _accountNavigatorKey,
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
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        return CustomTransitionPage<void>(
          key: state.pageKey,
          opaque: false,
          barrierDismissible: true,
          barrierColor: Colors.black54,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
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
  ],
  errorBuilder: (context, state) {
    return const _PlaceholderScreen(title: 'Page not found');
  },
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
