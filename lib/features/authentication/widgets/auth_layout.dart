import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';

/// Scrollable page with the Vilio brand, a title and the screen's content.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    required this.title,
    required this.subtitle,
    required this.children,
    super.key,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = VilioTypography.textTheme;

    return Scaffold(
      backgroundColor: VilioColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Brand(),
              const SizedBox(height: 28),
              Text(
                title,
                style: text.headlineMedium?.copyWith(
                  fontSize: 28,
                  height: VilioTypography.lineTight,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: text.bodyMedium?.copyWith(
                  fontSize: VilioTypography.size15,
                  height: VilioTypography.lineBody,
                  color: VilioColors.textMuted,
                ),
              ),
              const SizedBox(height: 22),
              ...children,
            ],
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Image.asset(
        'assets/icons/vilio-green-app-icon.png',
        width: 44,
        height: 44,
      ),
      const SizedBox(width: 10),
      Text(
        'Vilio',
        style: VilioTypography.textTheme.headlineMedium?.copyWith(fontSize: 24),
      ),
    ],
  );
}
