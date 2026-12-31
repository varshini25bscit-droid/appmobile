import 'package:material_ui/material_ui.dart';

import 'constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/supply_share_provider.dart';
import 'routes/app_routes.dart';
import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/hubs_guide_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/requests_screen.dart';
import 'screens/supply_dashboard_screen.dart';
import 'services/local_auth_service.dart';
import 'services/local_storage_service.dart';
import 'services/supply_repository.dart';
import 'theme/app_theme.dart';
import 'theme/supply_share_theme.dart';

/// Root application widget for SupplyShare disaster relief coordination.
class SupplyShareApp extends StatefulWidget {
  const SupplyShareApp({
    super.key,
    this.provider,
    this.authProvider,
    this.skipSplash = false,
  });

  final SupplyShareProvider? provider;
  final AuthProvider? authProvider;
  final bool skipSplash;

  @override
  State<SupplyShareApp> createState() => _SupplyShareAppState();
}

class _SupplyShareAppState extends State<SupplyShareApp> {
  late final SupplyShareProvider _provider;
  late final AuthProvider _authProvider;
  late final bool _ownsProvider;
  late final bool _ownsAuthProvider;
  final ThemeMode _themeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    final fallbackStorage = LocalStorageService.inMemory();
    _ownsProvider = widget.provider == null;
    _ownsAuthProvider = widget.authProvider == null;
    _provider = widget.provider ??
        SupplyShareProvider(SupplyRepository(fallbackStorage));
    _authProvider = widget.authProvider ??
        AuthProvider(LocalAuthService(fallbackStorage));
  }

  @override
  void dispose() {
    if (_ownsProvider) {
      _provider.dispose();
    }
    if (_ownsAuthProvider) {
      _authProvider.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      provider: _authProvider,
      child: SupplyShareScope(
        provider: _provider,
        child: MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: SupplyShareTheme.light,
          darkTheme: SupplyShareTheme.dark,
          themeMode: _themeMode,
          initialRoute: widget.skipSplash ? AppRoutes.home : AppRoutes.splash,
          onGenerateRoute: (settings) => AppRoutes.onGenerateRoute(
            settings,
            const _SupplyHomeShell(),
            isAuthenticated: _authProvider.isAuthenticated,
          ),
        ),
      ),
    );
  }
}

class _SupplyHomeShell extends StatefulWidget {
  const _SupplyHomeShell();

  @override
  State<_SupplyHomeShell> createState() => _SupplyHomeShellState();
}

class _SupplyHomeShellState extends State<_SupplyHomeShell> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      SupplyDashboardScreen(
        onNavigateTab: (index) => setState(() => _selectedIndex = index),
      ),
      const InventoryScreen(),
      const RequestsScreen(),
      const HubsGuideScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: destinations),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2),
            label: 'Inventory',
          ),
          NavigationDestination(
            icon: Icon(Icons.sos_outlined),
            selectedIcon: Icon(Icons.sos),
            label: 'Requests',
          ),
          NavigationDestination(
            icon: Icon(Icons.hub_outlined),
            selectedIcon: Icon(Icons.hub),
            label: 'Hubs',
          ),
        ],
      ),
    );
  }
}

/// Preserved legacy shell from the initial template.
class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.system;
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(onCalculate: () => setState(() => _selectedIndex = 1)),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    return MaterialApp(
      title: 'RainWater Calculator',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.calculate_outlined), selectedIcon: Icon(Icons.calculate), label: 'Calculate'),
            NavigationDestination(icon: Icon(Icons.history_outlined), selectedIcon: Icon(Icons.history), label: 'History'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Guide'),
          ],
        ),
      ),
    );
  }
}
