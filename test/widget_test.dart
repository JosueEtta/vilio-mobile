import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/app.dart';
import 'package:frontend/core/config/app_config.dart';

void main() {
  testWidgets('development app opens the Home destination', (tester) async {
    await tester.pumpWidget(const VilioApp(config: AppConfig.development));
    await tester.pumpAndSettle();

    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Explore'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    expect(find.text('Account'), findsOneWidget);
  });
}
