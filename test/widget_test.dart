import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/core/config/app_config.dart';

void main() {
  testWidgets('development app displays its environment', (tester) async {
    await tester.pumpWidget(
      const VilioApp(config: AppConfig.development),
    );

    expect(find.text('Vilio'), findsOneWidget);
    expect(find.text('Environment: Development'), findsOneWidget);
    expect(
      find.text('http://10.0.2.2:8000/api/'),
      findsOneWidget,
    );
  });
}
