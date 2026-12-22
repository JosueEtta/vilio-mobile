import 'package:flutter/widgets.dart';

import 'app.dart';
import 'core/config/app_config.dart';

void bootstrap(AppConfig config) {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(VilioApp(config: config));
}
