import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';

/// Scrolling page under a back button and a centred title.
class AuthHeaderPage extends StatelessWidget {
  const AuthHeaderPage({
    required this.title,
    required this.onBack,
    required this.children,
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: VilioColors.background,
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                VilioIconButton(
                  icon: Icons.arrow_back,
                  label: 'Back to Login',
                  onPressed: onBack,
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: VilioSizes.touchTarget),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
