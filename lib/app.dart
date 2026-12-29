import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/config/app_config.dart';
import 'core/routing/app_router.dart';
import 'core/theme/theme.dart';
import 'features/authentication/data/api_auth_repository.dart';
import 'features/authentication/data/auth_repository.dart';

class VilioApp extends StatefulWidget {
  const VilioApp({required this.config, super.key});

  final AppConfig config;

  @override
  State<VilioApp> createState() => _VilioAppState();
}

class _VilioAppState extends State<VilioApp> {
  late final AuthRepository _authRepository;
  late final ValueNotifier<bool> _authenticationState;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authRepository = ApiAuthRepository(apiBaseUrl: widget.config.apiBaseUrl);
    _authenticationState = ValueNotifier<bool>(false);
    _router = createAppRouter(
      isAuthenticated: _authenticationState,
      authRepository: _authRepository,
      onAuthenticationChanged: (value) => _authenticationState.value = value,
      onSignedIn: () => _authenticationState.value = true,
    );
  }

  @override
  void dispose() {
    _router.dispose();
    _authenticationState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Vilio',
      debugShowCheckedModeBanner: false,
      theme: VilioTheme.light,
      routerConfig: _router,
    );
  }
}
