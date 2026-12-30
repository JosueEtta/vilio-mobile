import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/home/data/mock_home_repository.dart';
import 'package:frontend/features/home/screens/home_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpHome(
    WidgetTester tester, {
    required MockHomeRepository repository,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: HomeScreen(repository: repository),
      ),
    );
  }

  testWidgets('shows the featured, popular and new release sections', (
    tester,
  ) async {
    final repository = MockHomeRepository(delay: Duration.zero);
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Find your next great read.'), findsOneWidget);
    expect(find.text('Learning Python'), findsOneWidget);
    expect(find.text('Popular books'), findsOneWidget);
    expect(find.text('New releases'), findsOneWidget);
    expect(find.text('Startup Basics for Africa'), findsOneWidget);
  });

  testWidgets('filters the displayed books by category', (tester) async {
    final repository = MockHomeRepository(delay: Duration.zero);
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter by category'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Business').last);
    await tester.tap(find.text('Show books'));
    await tester.pumpAndSettle();

    expect(find.text('Startup Basics for Africa'), findsOneWidget);
    expect(find.text('The Small Ledger'), findsOneWidget);
    expect(find.text('Learning Python'), findsNothing);
    expect(find.text('Category: Business'), findsOneWidget);
  });

  testWidgets('searches books by title', (tester) async {
    final repository = MockHomeRepository(delay: Duration.zero);
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField),
      'Startup Basics',
    );
    await tester.pumpAndSettle();

    expect(find.text('Startup Basics for Africa'), findsOneWidget);
    expect(find.text('The River Years'), findsNothing);
  });

  testWidgets('shows an empty state when no books are available', (
    tester,
  ) async {
    final repository = MockHomeRepository(
      delay: Duration.zero,
      scenario: MockHomeScenario.empty,
    );
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('No books available yet'), findsOneWidget);
  });

  testWidgets('shows an error state and retries after a failure', (
    tester,
  ) async {
    final repository = MockHomeRepository(
      delay: Duration.zero,
      scenario: MockHomeScenario.failure,
    );
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('Could not load books'), findsOneWidget);

    repository.scenario = MockHomeScenario.content;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();

    expect(find.text('Popular books'), findsOneWidget);
  });
}
