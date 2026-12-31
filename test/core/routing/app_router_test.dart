import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/routing/app_router.dart';
import 'package:frontend/features/home/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpRouter(WidgetTester tester) async {
    appAuthenticationState.value = true;
    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter));
    appRouter.go(AppRoutes.home);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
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
    await pumpRouter(tester);

    expectAppBarTitle('Home');
  });

  testWidgets('switches between all main destinations', (tester) async {
    await pumpRouter(tester);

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
    await pumpRouter(tester);

    appRouter.go('/explore/book/123');
    await tester.pumpAndSettle();

    expectAppBarTitle('Book Details: 123');
  });

  testWidgets('returns from book details to Explore with back navigation', (
    tester,
  ) async {
    await pumpRouter(tester);

    appRouter.go('/explore/book/123');
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expectAppBarTitle('Explore');
  });

  testWidgets('shows a safe fallback for an unknown route', (tester) async {
    await pumpRouter(tester);

    appRouter.go('/this-route-does-not-exist');
    await tester.pumpAndSettle();

    expectAppBarTitle('Page not found');
  });

  testWidgets('opens and closes the modal route with its Close button', (
    tester,
  ) async {
    await pumpRouter(tester);

    appRouter.push(AppRoutes.sampleModal);
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsOneWidget);
    expect(find.text('This is an example modal route.'), findsOneWidget);

    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsNothing);
    expectAppBarTitle('Home');
  });

  testWidgets('dismisses the modal route with back navigation', (tester) async {
    await pumpRouter(tester);

    appRouter.push(AppRoutes.sampleModal);
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Modal example'), findsNothing);
    expectAppBarTitle('Home');
  });

  testWidgets('dismisses the modal route when tapping outside it', (
    tester,
  ) async {
    await pumpRouter(tester);

    appRouter.push(AppRoutes.sampleModal);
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
