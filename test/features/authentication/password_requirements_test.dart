import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/features/authentication/widgets/password_requirements.dart';

void main() {
  test('password guidance only displays the configured minimum length', () {
    expect(passwordRules('short'), [('At least 8 characters', false)]);
    expect(passwordRules('long-enough'), [('At least 8 characters', true)]);
    // Numeric-only and letter-only values are not rejected by invented
    // frontend rules; the backend applies its additional validators.
    expect(passwordRules('12345678'), [('At least 8 characters', true)]);
    expect(passwordRules('abcdefgh'), [('At least 8 characters', true)]);
  });
}
