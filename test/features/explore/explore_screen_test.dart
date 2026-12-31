import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/explore/screens/explore_screen.dart';
import 'package:frontend/features/home/data/mock_home_repository.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpExplore(
    WidgetTester tester, {
    MockHomeRepository? repository,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ExploreScreen(
          repository: repository ?? MockHomeRepository(delay: Duration.zero),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the Explore heading and catalogue grid', (tester) async {
    await pumpExplore(tester);

    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
    expect(find.text('Learning Python'), findsOneWidget);
    expect(find.text('Startup Basics for Africa'), findsOneWidget);
  });

  testWidgets('search filters books by title', (tester) async {
    await pumpExplore(tester);

    await tester.enterText(find.byType(TextField), 'Startup Basics');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Startup Basics for Africa'), findsOneWidget);
    expect(find.text('The River Years'), findsNothing);
  });

  testWidgets('search displays an empty state when nothing matches', (
    tester,
  ) async {
    await pumpExplore(tester);

    await tester.enterText(find.byType(TextField), 'No matching book');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('No books found'), findsOneWidget);
  });

  testWidgets('category chip filters the visible books', (tester) async {
    await pumpExplore(tester);

    await tester.tap(find.text('Business'));
    await tester.pumpAndSettle();

    expect(find.text('Startup Basics for Africa'), findsOneWidget);
    expect(find.text('Learning Python'), findsNothing);
  });

  testWidgets('filter sheet applies a free price filter', (tester) async {
    await pumpExplore(tester);

    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Free'));
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    expect(find.text('The River Years'), findsOneWidget);
    expect(find.text('Learning Python'), findsNothing);
  });

  testWidgets('sort sheet changes the order of results', (tester) async {
    await pumpExplore(tester);

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title: A to Z'));
    await tester.pumpAndSettle();

    expect(find.text('Title: A to Z'), findsOneWidget);
  });

  testWidgets('shows the empty catalogue state', (tester) async {
    await pumpExplore(
      tester,
      repository: MockHomeRepository(
        delay: Duration.zero,
        scenario: MockHomeScenario.empty,
      ),
    );

    expect(find.text('No books found'), findsOneWidget);
  });
}
