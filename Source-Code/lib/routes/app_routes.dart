import 'package:material_ui/material_ui.dart';

import '../screens/create_account_screen.dart';
import '../screens/login_screen.dart';
import '../screens/splash_screen.dart';

/// Named route definitions with navigation protection for SupplyShare.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String requests = '/requests';
  static const String hubs = '/hubs';

  static Route<dynamic> onGenerateRoute(
    RouteSettings settings,
    Widget homeShell, {
    required bool isAuthenticated,
  }) {
    final name = settings.name;

    final Widget page = switch (name) {
      splash => const SplashScreen(),
      login => isAuthenticated ? homeShell : const LoginScreen(),
      register => isAuthenticated ? homeShell : const CreateAccountScreen(),
      _ => isAuthenticated ? homeShell : const LoginScreen(),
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
