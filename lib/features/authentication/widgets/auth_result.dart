import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';

/// Icon, title and explanation shown when a step is finished or has failed.
class AuthResultMessage extends StatelessWidget {
  const AuthResultMessage({
    required this.icon,
    required this.title,
    required this.message,
    this.background = VilioColors.surfaceMuted,
    this.foreground = VilioColors.text,
    this.outlined = false,
    super.key,
  });

  final IconData icon;
  final String title;
  final String message;
  final Color background;
  final Color foreground;
  final bool outlined;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        width: 72,
        height: 72,
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: background,
          border: outlined ? Border.all(color: foreground, width: 2) : null,
        ),
        child: Icon(icon, size: 32, color: foreground),
      ),
      Text(
        title,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
      ),
      const SizedBox(height: 8),
      Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 14,
          height: 1.5,
          color: VilioColors.textMuted,
        ),
      ),
      const SizedBox(height: 24),
    ],
  );
}
