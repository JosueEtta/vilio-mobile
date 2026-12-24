import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/core/config/app_config.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('development app opens the Home destination', (tester) async {
    await tester.pumpWidget(const VilioApp(config: AppConfig.development));
    await tester.pumpAndSettle();

    // The current page title must be in the AppBar.
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Home'),
      ),
      findsOneWidget,
    );

    // All four labels must be in the bottom navigation.
    final navigationBar = find.byType(NavigationBar);
    for (final destination in ['Home', 'Explore', 'Library', 'Account']) {
      expect(
        find.descendant(
          of: navigationBar,
          matching: find.text(destination),
        ),
        findsOneWidget,
      );
    }
  });
}
