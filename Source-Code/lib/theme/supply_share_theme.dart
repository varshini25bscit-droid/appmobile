import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Material 3 design system for SupplyShare using Navy Blue, Sky Blue, and White.
abstract final class SupplyShareTheme {
  static TextTheme _buildTextTheme(TextTheme base, Color primaryText, Color mutedText) {
    return base.copyWith(
      headlineMedium: base.headlineMedium?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.5,
        color: primaryText,
      ),
      headlineSmall: base.headlineSmall?.copyWith(
        fontWeight: FontWeight.w800,
        letterSpacing: -0.3,
        color: primaryText,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: -0.2,
        color: primaryText,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontWeight: FontWeight.w700,
        color: primaryText,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        height: 1.45,
        color: primaryText,
      ),
      bodySmall: base.bodySmall?.copyWith(
        height: 1.4,
        color: mutedText,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.3,
      ),
    );
  }

  /// Subtle elevated card decoration shared across SupplyShare surfaces.
  static BoxDecoration elevatedCardDecoration(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: isDark ? const Color(0xFF0F2236) : AppConstants.pureWhite,
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      border: Border.all(
        color: isDark ? const Color(0xFF1D3854) : AppConstants.borderSubtle,
      ),
      boxShadow: [
        BoxShadow(
          color: (isDark ? Colors.black : AppConstants.navyPrimary)
              .withValues(alpha: isDark ? 0.28 : 0.06),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  static ThemeData get light {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppConstants.navyPrimary,
      brightness: Brightness.light,
      primary: AppConstants.navyPrimary,
      onPrimary: AppConstants.pureWhite,
      primaryContainer: AppConstants.skyBlueTint,
      onPrimaryContainer: AppConstants.navyPrimary,
      secondary: AppConstants.skyBlue,
      onSecondary: AppConstants.pureWhite,
      secondaryContainer: const Color(0xFFEBF6FF),
      onSecondaryContainer: AppConstants.navyMuted,
      surface: AppConstants.pureWhite,
      onSurface: AppConstants.navyPrimary,
      onSurfaceVariant: AppConstants.textSecondary,
      error: AppConstants.statusDanger,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppConstants.iceSurface,
      textTheme: _buildTextTheme(
        ThemeData.light().textTheme,
        AppConstants.navyPrimary,
        AppConstants.textSecondary,
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: AppConstants.iceSurface,
        foregroundColor: AppConstants.navyPrimary,
        titleTextStyle: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.3,
          color: AppConstants.navyPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: AppConstants.pureWhite,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          side: const BorderSide(color: AppConstants.borderSubtle),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(999),
        ),
        side: const BorderSide(color: AppConstants.borderSubtle),
        selectedColor: AppConstants.skyBlueTint,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppConstants.pureWhite,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.borderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.borderSubtle),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: const BorderSide(color: AppConstants.skyBlue, width: 1.6),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: AppConstants.pureWhite,
        indicatorColor: AppConstants.skyBlueTint,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: AppConstants.navyPrimary);
          }
          return const IconThemeData(color: AppConstants.textSecondary);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          return TextStyle(
            fontSize: 12,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
            color: states.contains(WidgetState.selected)
                ? AppConstants.navyPrimary
                : AppConstants.textSecondary,
          );
        }),
      ),
    );
  }

  static ThemeData get dark {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppConstants.skyBlue,
      brightness: Brightness.dark,
      primary: AppConstants.skyBlueBright,
      onPrimary: AppConstants.navyDeep,
      primaryContainer: AppConstants.navyMuted,
      onPrimaryContainer: AppConstants.pureWhite,
      secondary: AppConstants.skyBlue,
      surface: const Color(0xFF0F2236),
      onSurface: AppConstants.pureWhite,
      onSurfaceVariant: const Color(0xFF9FB3C8),
      error: const Color(0xFFF87171),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppConstants.navyDeep,
      textTheme: _buildTextTheme(
        ThemeData.dark().textTheme,
        AppConstants.pureWhite,
        const Color(0xFF9FB3C8),
      ),
      appBarTheme: const AppBarTheme(
        centerTitle: false,
        scrolledUnderElevation: 0,
        backgroundColor: AppConstants.navyDeep,
        foregroundColor: AppConstants.pureWhite,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: const Color(0xFF0F2236),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
          side: const BorderSide(color: Color(0xFF1D3854)),
        ),
      ),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: Color(0xFF0A1B2D),
        indicatorColor: AppConstants.navyMuted,
      ),
    );
  }
}
