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
      MaterialApp(home: HomeScreen(repository: repository)),
    );
  }

  testWidgets('shows the featured, popular and new release sections', (
    tester,
  ) async {
    final repository = MockHomeRepository(delay: Duration.zero);
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();
    expect(find.text('Find your next great read.'), findsOneWidget);
    expect(find.text('Learning Python'), findsWidgets);
    expect(find.text('Popular books'), findsOneWidget);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(find.text('New releases'), findsOneWidget);
    expect(find.text('Startup Basics for Africa'), findsWidgets);
  });

  testWidgets('filters the displayed books by category', (tester) async {
    final repository = MockHomeRepository(delay: Duration.zero);
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter by category'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.hintText == 'Search categories...',
      ),
      'busi',
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    await tester.tap(find.text('Business').last);
    await tester.ensureVisible(find.text('Show books'));
    await tester.tap(find.text('Show books'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(find.text('Startup Basics for Africa'), findsWidgets);
    expect(find.text('The Small Ledger'), findsOneWidget);
    expect(find.text('Learning Python'), findsNothing);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 900));
    await tester.pumpAndSettle();
    expect(find.text('Category: Business'), findsOneWidget);
  });

  testWidgets('searches books by title', (tester) async {
    final repository = MockHomeRepository(delay: Duration.zero);
    await pumpHome(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Startup Basics');
    await tester.pumpAndSettle();

    expect(find.text('Startup Basics for Africa'), findsWidgets);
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

  testWidgets('does not overflow on a narrow screen with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpHome(
      tester,
      repository: MockHomeRepository(delay: Duration.zero),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
