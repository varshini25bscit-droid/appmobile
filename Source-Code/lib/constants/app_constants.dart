import 'package:material_ui/material_ui.dart';

/// Application-wide constants, brand palette, and layout tokens for SupplyShare.
abstract final class AppConstants {
  static const String appName = 'SupplyShare';
  static const String appTagline = 'Disaster Relief & Supply Coordination';
  static const String appVersion = '1.0.0+1';

  // Brand Palette: Navy Blue, Sky Blue, and Crisp White
  static const Color navyPrimary = Color(0xFF0A2540);
  static const Color navyDeep = Color(0xFF061627);
  static const Color navyMuted = Color(0xFF1E3A5F);
  static const Color skyBlue = Color(0xFF0EA5E9);
  static const Color skyBlueBright = Color(0xFF38BDF8);
  static const Color skyBlueTint = Color(0xFFE0F2FE);
  static const Color pureWhite = Color(0xFFFFFFFF);
  static const Color iceSurface = Color(0xFFF4F8FC);
  static const Color borderSubtle = Color(0xFFE2ECF5);
  static const Color textSecondary = Color(0xFF52667A);

  // Semantic status colors
  static const Color statusSuccess = Color(0xFF15803D);
  static const Color statusWarning = Color(0xFFD97706);
  static const Color statusDanger = Color(0xFFDC2626);

  // Local storage keys (offline-first persistence)
  static const String storageSuppliesKey = 'supplyshare_supplies_v1';
  static const String storageRequestsKey = 'supplyshare_requests_v1';
  static const String storageHubsKey = 'supplyshare_hubs_v1';
  static const String storageThemeModeKey = 'supplyshare_theme_mode_v1';
  static const String storageAuthUsersKey = 'supplyshare_auth_users_v1';
  static const String storageAuthSessionKey = 'supplyshare_auth_session_v1';
  static const String storageChecklistKey = 'supplyshare_checklist_v1';
  static const String storageCommunityListingsKey = 'supplyshare_community_v1';

  // Spacing tokens
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 20;
  static const double space2xl = 24;

  // Radius tokens
  static const double radiusSm = 12;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusXl = 24;

  // Responsive breakpoints
  static const double tabletBreakpoint = 640;
  static const double maxContentWidth = 960;
}
