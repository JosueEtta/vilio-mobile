/// Result returned by an authentication action.
///
/// The UI depends on this contract rather than making HTTP requests. A
/// repository can implement [AuthActions] when API integration is scheduled.
enum AuthActionStatus {
  success,
  invalidCredentials,
  accountNotVerified,
  accountInactive,
  rateLimited,
  invalidLink,
  expiredLink,
  alreadyUsed,
  failure,
}

class AuthActionResult {
  const AuthActionResult({
    required this.status,
    this.message,
  });

  final AuthActionStatus status;
  final String? message;

  bool get isSuccess => status == AuthActionStatus.success;
}

/// Authentication operations required by the screens.
///
/// This interface is the integration point for the future Django API client.
abstract interface class AuthActions {
  Future<AuthActionResult> login({
    required String email,
    required String password,
  });

  Future<AuthActionResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  });

  Future<AuthActionResult> signInWithGoogle();

  Future<AuthActionResult> resendVerification({
    required String email,
  });

  Future<AuthActionResult> verifyEmail({
    required String token,
  });

  Future<AuthActionResult> requestPasswordReset({
    required String email,
  });

  Future<AuthActionResult> resetPassword({
    required String token,
    required String password,
  });
}

/// Safe default used until a real authentication repository is connected.
///
/// It deliberately does not pretend that login, registration, verification,
/// or password recovery succeeded.
class UnavailableAuthActions implements AuthActions {
  const UnavailableAuthActions();

  AuthActionResult _unavailable() => const AuthActionResult(
    status: AuthActionStatus.failure,
    message: 'This action is not connected yet. Please try again later.',
  );

  @override
  Future<AuthActionResult> login({
    required String email,
    required String password,
  }) async => _unavailable();

  @override
  Future<AuthActionResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) async => _unavailable();

  @override
  Future<AuthActionResult> signInWithGoogle() async => _unavailable();

  @override
  Future<AuthActionResult> resendVerification({
    required String email,
  }) async => _unavailable();

  @override
  Future<AuthActionResult> verifyEmail({
    required String token,
  }) async => _unavailable();

  @override
  Future<AuthActionResult> requestPasswordReset({
    required String email,
  }) async => _unavailable();

  @override
  Future<AuthActionResult> resetPassword({
    required String token,
    required String password,
  }) async => _unavailable();
}
