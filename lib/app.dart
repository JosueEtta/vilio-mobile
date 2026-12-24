import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/routing/app_router.dart';
import 'core/theme/theme.dart';

class VilioApp extends StatelessWidget {
  const VilioApp({required this.config, super.key});

  final AppConfig config;

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vilio',
      debugShowCheckedModeBanner: false,
      theme: VilioTheme.light,
      routerConfig: appRouter,
    );
  }
}
