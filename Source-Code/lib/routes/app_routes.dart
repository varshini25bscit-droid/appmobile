import 'package:material_ui/material_ui.dart';

/// Named route definitions for SupplyShare navigation.
abstract final class AppRoutes {
  static const String home = '/';
  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String requests = '/requests';
  static const String hubs = '/hubs';

  static Route<dynamic> onGenerateRoute(RouteSettings settings, Widget homeShell) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => homeShell,
    );
  }
}
