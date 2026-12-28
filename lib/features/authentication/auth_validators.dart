/// Returns a field error when [value] is empty.
String? validateRequired(String? value, String fieldName) {
  if (value == null || value.trim().isEmpty) {
    return '$fieldName is required.';
  }
  return null;
}

/// Validates the email format without imposing account-specific rules.
String? validateEmail(String? value) {
  final requiredError = validateRequired(value, 'Email address');
  if (requiredError != null) return requiredError;

  final email = value!.trim();
  final emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  if (!emailPattern.hasMatch(email)) {
    return 'Enter a valid email address.';
  }
  return null;
}

/// Checks that a confirmation field matches the original password.
String? validatePasswordConfirmation(
  String? confirmation,
  String password,
) {
  final requiredError = validateRequired(confirmation, 'Confirm password');
  if (requiredError != null) return requiredError;

  if (confirmation != password) {
    return 'Passwords do not match.';
  }
  return null;
}
