import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme.dart';
import '../../../shared/widgets/vilio_widgets.dart';

/// The "or" divider followed by the Google button.
class GoogleSignInSection extends StatelessWidget {
  const GoogleSignInSection({
    required this.busy,
    required this.onPressed,
    super.key,
  });

  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Row(
          children: [
            Expanded(child: Divider(color: VilioColors.border)),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'or',
                style: TextStyle(fontSize: 13, color: VilioColors.textMuted),
              ),
            ),
            Expanded(child: Divider(color: VilioColors.border)),
          ],
        ),
      ),
      VilioOutlinedButton(
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/icons/google.png', width: 20, height: 20),
            if (busy) ...[
              const SizedBox(width: 12),
              const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 3),
              ),
            ],
          ],
        ),
        label: busy ? 'Connecting to Google…' : 'Continue with Google',
        onPressed: onPressed,
      ),
    ],
  );
}
