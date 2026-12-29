import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// The minimum-length rule configured by Django's default password validator.
///
/// Other backend validators also check similarity to user information,
/// common passwords, and entirely numeric passwords. Those checks remain
/// authoritative on the server and are not approximated in the UI.
List<(String, bool)> passwordRules(String password) => [
  ('At least 8 characters', password.length >= 8),
];

class PasswordRequirements extends StatelessWidget {
  const PasswordRequirements({required this.password, super.key});

  final String password;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Password requirement',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
      ),
      for (final (text, met) in passwordRules(password))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Icon(
                met ? Icons.check_circle : Icons.circle_outlined,
                size: 18,
                color: met ? VilioColors.primary : VilioColors.border,
                semanticLabel: met ? 'Met' : 'Not met',
              ),
              const SizedBox(width: 8),
              Text(
                text,
                style: const TextStyle(
                  fontSize: 13,
                  color: VilioColors.textMuted,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}
