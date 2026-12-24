import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/routing/app_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpRouter(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp.router(routerConfig: appRouter));
    appRouter.go(AppRoutes.home);
    await tester.pumpAndSettle();
  }

  testWidgets('starts on the Home destination', (tester) async {
    await pumpRouter(tester);

    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('switches between all main destinations', (tester) async {
    await pumpRouter(tester);

    await tester.tap(find.byIcon(Icons.explore_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Explore'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.library_books_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('Account'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('opens a book details route', (tester) async {
    await pumpRouter(tester);

    appRouter.go('/explore/book/123');
    await tester.pumpAndSettle();

    expect(find.text('Book Details: 123'), findsOneWidget);
  });

  testWidgets('returns from book details to Explore with back navigation', (
    tester,
  ) async {
    await pumpRouter(tester);

    appRouter.go('/explore/book/123');
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();

    expect(find.text('Explore'), findsOneWidget);
  });

  testWidgets('shows a safe fallback for an unknown route', (tester) async {
    await pumpRouter(tester);

    appRouter.go('/this-route-does-not-exist');
    await tester.pumpAndSettle();

    expect(find.text('Page not found'), findsOneWidget);
  });
}
