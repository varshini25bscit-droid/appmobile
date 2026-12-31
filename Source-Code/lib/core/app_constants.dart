/// Application-wide constants and design tokens for SupplyShare.
abstract final class AppConstants {
  static const String appName = 'SupplyShare';
  static const String appTagline = 'Disaster Relief & Supply Coordination';
  static const String appVersion = '1.0.0+1';

  // Local storage keys (offline-first persistence)
  static const String storageSuppliesKey = 'supplyshare_supplies_v1';
  static const String storageRequestsKey = 'supplyshare_requests_v1';
  static const String storageHubsKey = 'supplyshare_hubs_v1';
  static const String storageThemeModeKey = 'supplyshare_theme_mode_v1';

  // Spacing tokens
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 20;
  static const double space2xl = 24;

  // Radius tokens
  static const double radiusSm = 10;
  static const double radiusMd = 16;
  static const double radiusLg = 20;
  static const double radiusXl = 24;
}
