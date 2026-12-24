import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/core/config/app_config.dart';

void main() {
  testWidgets('development app starts with the splash screen', (tester) async {
    await tester.pumpWidget(
      const VilioApp(config: AppConfig.development),
    );

    expect(find.text('Welcome to Vilio'), findsOneWidget);
  });
}
