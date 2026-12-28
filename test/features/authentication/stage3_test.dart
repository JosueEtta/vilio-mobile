import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/theme.dart';
import 'package:frontend/features/authentication/data/mock_auth_repository.dart';
import 'package:frontend/features/authentication/screens/email_verification_screen.dart';
import 'package:frontend/features/authentication/screens/registration_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final repository = MockAuthRepository(delay: Duration.zero);

  Future<void> open(WidgetTester tester, Widget screen) =>
      tester.pumpWidget(MaterialApp(theme: VilioTheme.light, home: screen));

  testWidgets('registration validates and then passes the email', (t) async {
    String? registered;
    await open(
      t,
      RegistrationScreen(
        repository: repository,
        onRegistered: (email) => registered = email,
        onSignedIn: () {},
        onLogIn: () {},
      ),
    );
    final button = find.widgetWithText(FilledButton, 'Create Account');
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pump();
    expect(find.text('Enter your first name.'), findsOneWidget);

    final fields = find.byType(TextFormField);
    const values = ['Ada', 'Obi', 'ada@mail.com', 'secret123', 'secret123'];
    for (var i = 0; i < values.length; i++) {
      await t.enterText(fields.at(i), values[i]);
    }
    await t.ensureVisible(button);
    await t.tap(button);
    await t.pumpAndSettle();
    expect(registered, 'ada@mail.com');
  });

  testWidgets('verification masks the email', (t) async {
    await open(
      t,
      EmailVerificationScreen(
        repository: repository,
        email: 'ada@mail.com',
        onLogIn: () {},
      ),
    );
    expect(find.text('a•••••@mail.com'), findsOneWidget);
  });
}
