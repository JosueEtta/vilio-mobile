import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// The prototype's password rules and whether [password] meets each one.
List<(String, bool)> passwordRules(String password) => [
  ('At least 8 characters', password.length >= 8),
  ('At least one letter', password.contains(RegExp('[A-Za-z]'))),
  ('At least one number', password.contains(RegExp('[0-9]'))),
];

class PasswordRequirements extends StatelessWidget {
  const PasswordRequirements({required this.password, super.key});

  final String password;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text(
        'Password requirements',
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
