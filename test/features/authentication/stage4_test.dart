import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/theme.dart';
import 'package:frontend/features/authentication/data/auth_repository.dart';
import 'package:frontend/features/authentication/data/mock_auth_repository.dart';
import 'package:frontend/features/authentication/screens/forgot_password_screen.dart';
import 'package:frontend/features/authentication/screens/reset_password_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final repository = MockAuthRepository(delay: Duration.zero);

  Future<void> open(WidgetTester tester, Widget screen) =>
      tester.pumpWidget(MaterialApp(theme: VilioTheme.light, home: screen));

  testWidgets('forgot password shows the generic message', (t) async {
    await open(t, ForgotPasswordScreen(repository: repository, onLogIn: () {}));
    await t.enterText(find.byType(TextFormField), 'a@b.co');
    await t.tap(find.text('Send Reset Link'));
    await t.pumpAndSettle();
    expect(find.text('Check your email'), findsOneWidget);
  });

  testWidgets('an expired link offers a new one', (t) async {
    var requested = 0;
    await open(
      t,
      ResetPasswordScreen(
        repository: repository,
        linkStatus: AuthStatus.expiredLink,
        onLogIn: () {},
        onRequestNewLink: () => requested++,
      ),
    );
    await t.ensureVisible(find.text('Request a new reset link'));
    await t.tap(find.text('Request a new reset link'));
    expect(requested, 1);
  });
}
