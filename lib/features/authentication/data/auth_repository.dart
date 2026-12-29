/// Outcomes the authentication screens know how to display.
enum AuthStatus {
  success,
  invalidCredentials,
  unverified,
  inactive,
  lockedOut,
  cancelled,
  emailTaken,
  accountExists,
  expiredLink,
  invalidLink,
  usedLink,
  networkError,
  failure,
}

class AuthResult {
  const AuthResult(this.status, {this.retryAfter});

  final AuthStatus status;

  /// How long to wait, set only for [AuthStatus.lockedOut].
  final Duration? retryAfter;
}

/// Contract shared by the real API repository and the UI test fake.
abstract interface class AuthRepository {
  Future<bool> restoreSession();

  Future<void> logout();

  Future<AuthResult> login({required String email, required String password});

  Future<AuthResult> continueWithGoogle();

  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<AuthResult> resendVerification(String email);

  Future<AuthResult> verifyEmail(String token);

  Future<AuthResult> sendResetLink(String email);

  Future<AuthResult> resetPassword(String newPassword);
}
