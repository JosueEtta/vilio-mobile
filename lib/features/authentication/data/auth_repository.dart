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

/// Contract the screens depend on. The real backend implements it later.
abstract interface class AuthRepository {
  Future<AuthResult> login({required String email, required String password});

  Future<AuthResult> continueWithGoogle();

  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<AuthResult> resendVerification(String email);

  Future<AuthResult> sendResetLink(String email);

  Future<AuthResult> resetPassword(String newPassword);
}
