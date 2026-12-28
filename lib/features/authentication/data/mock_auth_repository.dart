import 'auth_repository.dart';

/// Fake authentication for isolated UI tests. Nothing leaves the device.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({
    this.delay = const Duration(milliseconds: 800),
    this.outcome = AuthStatus.success,
  });

  static const maxAttempts = 5;
  static const lockDuration = Duration(minutes: 1);

  final Duration delay;
  AuthStatus outcome;
  int _failedLogins = 0;
  DateTime? _lockedUntil;

  Future<AuthResult> _respond([AuthResult? result]) =>
      Future.delayed(delay, () => result ?? AuthResult(outcome));

  @override
  Future<bool> restoreSession() async => false;

  @override
  Future<void> logout() async {}

  @override
  Future<AuthResult> login({required String email, required String password}) {
    final now = DateTime.now();
    final lockedUntil = _lockedUntil;
    if (lockedUntil != null && now.isBefore(lockedUntil)) {
      return _respond(
        AuthResult(
          AuthStatus.lockedOut,
          retryAfter: lockedUntil.difference(now),
        ),
      );
    }
    if (outcome == AuthStatus.invalidCredentials) {
      _failedLogins++;
    } else if (outcome == AuthStatus.success) {
      _failedLogins = 0;
    }
    if (_failedLogins >= maxAttempts) {
      _failedLogins = 0;
      _lockedUntil = now.add(lockDuration);
      return _respond(
        const AuthResult(AuthStatus.lockedOut, retryAfter: lockDuration),
      );
    }
    return _respond();
  }

  @override
  Future<AuthResult> continueWithGoogle() => _respond();

  @override
  Future<AuthResult> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
  }) => _respond();

  @override
  Future<AuthResult> resendVerification(String email) => _respond();

  @override
  Future<AuthResult> verifyEmail(String token) => _respond();

  @override
  Future<AuthResult> sendResetLink(String email) => _respond();

  @override
  Future<AuthResult> resetPassword(String newPassword) => _respond();
}
