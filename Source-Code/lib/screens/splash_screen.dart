import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/supply_share_logo.dart';

/// Animated launch screen with emergency preparedness identity and auto-navigation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({
    super.key,
    this.autoNavigateDelay = const Duration(milliseconds: 2400),
  });

  final Duration autoNavigateDelay;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _introController;
  late final AnimationController _pulseController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;
  Timer? _navTimer;

  @override
  void initState() {
    super.initState();
    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _fadeAnimation = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeOutCubic,
    );
    _scaleAnimation = Tween<double>(begin: 0.82, end: 1.0).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutBack),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.14),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _introController, curve: Curves.easeOutCubic),
    );

    _introController.forward();
    _navTimer = Timer(widget.autoNavigateDelay, _navigateToLogin);
  }

  void _navigateToLogin() {
    if (!mounted) return;
    final isAuthenticated = AuthScope.of(context).isAuthenticated;
    Navigator.of(context).pushReplacementNamed(
      isAuthenticated ? AppRoutes.home : AppRoutes.login,
    );
  }

  @override
  void dispose() {
    _navTimer?.cancel();
    _introController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppConstants.navyDeep,
              AppConstants.navyPrimary,
              AppConstants.navyMuted,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.space2xl,
              vertical: AppConstants.space2xl,
            ),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppConstants.pureWhite.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppConstants.skyBlueBright.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.shield_rounded,
                          size: 14,
                          color: AppConstants.skyBlueBright,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'EMERGENCY READY',
                          style: TextStyle(
                            color: AppConstants.skyBlueTint,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: AnimatedBuilder(
                      animation: _pulseController,
                      builder: (context, child) {
                        final scale = 1.0 + (_pulseController.value * 0.04);
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: const SupplyShareLogo(size: 112, showPulse: true),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.space2xl),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      children: [
                        const Text(
                          AppConstants.appName,
                          style: TextStyle(
                            color: AppConstants.pureWhite,
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceSm),
                        const Text(
                          'Disaster Preparedness & Resource Sharing',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppConstants.skyBlueTint,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        Text(
                          'Connecting relief hubs, field responders, and critical supplies in real time.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppConstants.pureWhite.withValues(alpha: 0.72),
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(),
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      SizedBox(
                        width: 140,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: const LinearProgressIndicator(
                            minHeight: 4,
                            backgroundColor: AppConstants.navyMuted,
                            color: AppConstants.skyBlueBright,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceMd),
                      Text(
                        'Initializing offline-first dispatch...',
                        style: TextStyle(
                          color: AppConstants.skyBlueTint.withValues(alpha: 0.8),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
