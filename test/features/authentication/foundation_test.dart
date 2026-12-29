import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/core/theme/theme.dart';
import 'package:frontend/features/authentication/data/auth_repository.dart';
import 'package:frontend/features/authentication/data/mock_auth_repository.dart';
import 'package:frontend/features/authentication/widgets/auth_banner.dart';
import 'package:frontend/features/authentication/widgets/auth_layout.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('five consecutive wrong passwords lock the login', () async {
    final repository = MockAuthRepository(
      delay: Duration.zero,
      outcome: AuthStatus.invalidCredentials,
    );
    Future<AuthResult> login() =>
        repository.login(email: 'a@b.co', password: 'x');

    for (var i = 0; i < 4; i++) {
      expect((await login()).status, AuthStatus.invalidCredentials);
    }
    final fifth = await login();
    expect(fifth.status, AuthStatus.lockedOut);
    expect(fifth.retryAfter, MockAuthRepository.lockDuration);

    repository.outcome = AuthStatus.success;
    expect((await login()).status, AuthStatus.lockedOut);
  });

  testWidgets('layout and banner fit a narrow screen', (tester) async {
    tester.view.physicalSize = const Size(320, 560);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var retries = 0;

    await tester.pumpWidget(
      MaterialApp(
        theme: VilioTheme.light,
        home: AuthLayout(
          title: 'Welcome back',
          subtitle: 'Sign in to continue your reading journey.',
          children: [
            AuthBanner(
              message: "We couldn't connect. Check your connection.",
              actionLabel: 'Retry',
              onAction: () => retries++,
            ),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Retry'));

    expect(retries, 1);
    expect(tester.takeException(), isNull);
  });
}
