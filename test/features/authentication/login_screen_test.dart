import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/theme.dart';
import 'package:frontend/features/authentication/data/auth_repository.dart';
import 'package:frontend/features/authentication/data/mock_auth_repository.dart';
import 'package:frontend/features/authentication/screens/login_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  var signedIn = 0;
  var createAccount = 0;

  Future<void> open(WidgetTester tester, AuthStatus outcome) async {
    signedIn = 0;
    createAccount = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VilioTheme.light,
        home: LoginScreen(
          repository: MockAuthRepository(
            delay: Duration.zero,
            outcome: outcome,
          ),
          onSignedIn: () => signedIn++,
          onCreateAccount: () => createAccount++,
          onForgotPassword: () {},
          onResendVerification: () {},
        ),
      ),
    );
  }

  Future<void> logIn(WidgetTester tester) async {
    await tester.enterText(find.byType(TextFormField).first, 'a@b.co');
    await tester.enterText(find.byType(TextFormField).last, 'secret');
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
  }

  testWidgets('empty form shows validation messages', (tester) async {
    await open(tester, AuthStatus.success);
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pump();

    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(signedIn, 0);
  });

  testWidgets('valid login signs in', (tester) async {
    await open(tester, AuthStatus.success);
    await logIn(tester);
    expect(signedIn, 1);
  });

  testWidgets('wrong password keeps the typed email', (tester) async {
    await open(tester, AuthStatus.invalidCredentials);
    await logIn(tester);

    expect(find.text('The email or password is incorrect.'), findsOneWidget);
    expect(find.text('a@b.co'), findsOneWidget);
  });

  testWidgets('Create Account navigates', (tester) async {
    await open(tester, AuthStatus.success);
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    expect(createAccount, 1);
  });
}
