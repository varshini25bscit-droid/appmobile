import 'package:material_ui/material_ui.dart';

import '../screens/create_account_screen.dart';
import '../screens/login_screen.dart';
import '../screens/splash_screen.dart';

/// Named route definitions and smooth transitions for SupplyShare navigation.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String requests = '/requests';
  static const String hubs = '/hubs';

  static Route<dynamic> onGenerateRoute(RouteSettings settings, Widget homeShell) {
    final Widget page = switch (settings.name) {
      splash => const SplashScreen(),
      login => const LoginScreen(),
      register => const CreateAccountScreen(),
      _ => homeShell,
    };

    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 420),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.03),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}
