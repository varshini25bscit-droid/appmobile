import 'package:material_ui/material_ui.dart';

import 'constants/app_constants.dart';
import 'providers/auth_provider.dart';
import 'providers/supply_share_provider.dart';
import 'routes/app_routes.dart';
import 'screens/assessment_screen.dart';
import 'screens/calculator_screen.dart';
import 'screens/checklist_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/inventory_screen.dart';
import 'screens/profile_screen.dart';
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
        key: const ValueKey('tab-home'),
        onNavigateTab: (index) => setState(() => _selectedIndex = index),
      ),
      AssessmentScreen(
        key: const ValueKey('tab-assessment'),
        onNavigateChecklist: () => setState(() => _selectedIndex = 3),
      ),
      const InventoryScreen(key: ValueKey('tab-resources')),
      const ChecklistScreen(key: ValueKey('tab-checklist')),
      const ProfileScreen(key: ValueKey('tab-profile')),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 240),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.02, 0),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: destinations[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics_rounded),
            label: 'Assessment',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2_rounded),
            label: 'Resources',
          ),
          NavigationDestination(
            icon: Icon(Icons.checklist_outlined),
            selectedIcon: Icon(Icons.checklist_rounded),
            label: 'Checklist',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profile',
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
