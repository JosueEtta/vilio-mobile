import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/routing/app_router.dart';
import 'package:go_router/go_router.dart';
import 'package:frontend/features/home/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<GoRouter> pumpRouter(WidgetTester tester) async {
    final authState = ValueNotifier<bool>(false);
    final router = createAppRouter(isAuthenticated: authState);
    addTearDown(authState.dispose);
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    // Let the splash screen finish its session check before navigating.
    await tester.pumpAndSettle();

    // The routing tests exercise authenticated destinations, so sign in only
    // after the startup session check has completed.
    authState.value = true;
    router.go(AppRoutes.home);
    await tester.pumpAndSettle();

    return router;
  }

  void expectAppBarTitle(String title) {
    if (title == 'Home') {
      expect(find.byType(HomeScreen), findsOneWidget);
      return;
    }
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text(title)),
      findsOneWidget,
    );
  }

  testWidgets('starts on the Home destination', (tester) async {
    final router = await pumpRouter(tester);

    expectAppBarTitle('Home');
  });

  testWidgets('switches between all main destinations', (tester) async {
    final router = await pumpRouter(tester);

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pumpAndSettle();
    expectAppBarTitle('Explore');

    await tester.tap(find.byIcon(Icons.library_books_outlined));
    await tester.pumpAndSettle();
    expectAppBarTitle('Library');

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expectAppBarTitle('Account');

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expectAppBarTitle('Home');
  });

  testWidgets('opens a book details route', (tester) async {
    final router = await pumpRouter(tester);

    router.go('/explore/book/123');
    await tester.pumpAndSettle();

    expectAppBarTitle('Book Details: 123');
  });

  testWidgets('returns from book details to Explore with back navigation', (
    tester,
  ) async {
    final router = await pumpRouter(tester);

    router.go('/explore/book/123');
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expectAppBarTitle('Explore');
  });

  testWidgets('shows a safe fallback for an unknown route', (tester) async {
    final router = await pumpRouter(tester);

    router.go('/this-route-does-not-exist');
    await tester.pumpAndSettle();

    expectAppBarTitle('Page not found');
  });

  testWidgets('opens and closes the modal route with its Close button', (
    tester,
  ) async {
    final router = await pumpRouter(tester);

    router.push(AppRoutes.sampleModal);
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsOneWidget);
    expect(find.text('This is an example modal route.'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsNothing);
    expectAppBarTitle('Home');
  });

  testWidgets('dismisses the modal route with back navigation', (tester) async {
    final router = await pumpRouter(tester);

    router.push(AppRoutes.sampleModal);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsNothing);
    expectAppBarTitle('Home');
  });

  testWidgets('dismisses the modal route when tapping outside it', (
    tester,
  ) async {
    final router = await pumpRouter(tester);

    router.push(AppRoutes.sampleModal);
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsOneWidget);

    await tester.tapAt(const Offset(8, 8));
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsNothing);
    expectAppBarTitle('Home');
  });

  testWidgets('redirects signed-out users from protected routes', (
    tester,
  ) async {
    final authState = ValueNotifier<bool>(false);
    final router = createAppRouter(isAuthenticated: authState);
    addTearDown(router.dispose);
    addTearDown(authState.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go(AppRoutes.protectedExample);
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Protected example'), findsNothing);
  });

  testWidgets('redirects signed-out users from every main tab', (tester) async {
    final authState = ValueNotifier<bool>(false);
    final router = createAppRouter(isAuthenticated: authState);
    addTearDown(router.dispose);
    addTearDown(authState.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    for (final route in [
      AppRoutes.home,
      AppRoutes.explore,
      AppRoutes.library,
      AppRoutes.account,
    ]) {
      router.go(route);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
    }
  });

  testWidgets('redirects signed-in users away from login and registration', (
    tester,
  ) async {
    final authState = ValueNotifier<bool>(true);
    final router = createAppRouter(isAuthenticated: authState);
    addTearDown(router.dispose);
    addTearDown(authState.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));

    router.go(AppRoutes.login);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsNothing);
    expectAppBarTitle('Home');

    router.go(AppRoutes.register);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Create Account'), findsNothing);
    expectAppBarTitle('Home');
  });

  testWidgets('allows signed-in users to open protected routes', (
    tester,
  ) async {
    final authState = ValueNotifier<bool>(true);
    final router = createAppRouter(isAuthenticated: authState);
    addTearDown(router.dispose);
    addTearDown(authState.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.go(AppRoutes.protectedExample);
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Protected example'),
      ),
      findsOneWidget,
    );
    expect(find.text('Welcome back'), findsNothing);
  });
}
