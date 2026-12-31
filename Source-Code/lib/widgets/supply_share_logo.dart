import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Custom vector-style brand emblem for SupplyShare emergency resource sharing.
class SupplyShareLogo extends StatelessWidget {
  const SupplyShareLogo({
    super.key,
    this.size = 88,
    this.showPulse = false,
  });

  final double size;
  final bool showPulse;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (showPulse)
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppConstants.skyBlueBright.withValues(alpha: 0.16),
                border: Border.all(
                  color: AppConstants.skyBlueBright.withValues(alpha: 0.35),
                  width: 1.5,
                ),
              ),
            ),
          Container(
            width: size * 0.84,
            height: size * 0.84,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  AppConstants.navyMuted,
                  AppConstants.skyBlue,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(size * 0.26),
              border: Border.all(
                color: AppConstants.skyBlueTint.withValues(alpha: 0.45),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppConstants.skyBlue.withValues(alpha: 0.32),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.shield_outlined,
                  size: size * 0.54,
                  color: AppConstants.pureWhite.withValues(alpha: 0.92),
                ),
                Icon(
                  Icons.volunteer_activism_rounded,
                  size: size * 0.26,
                  color: AppConstants.skyBlueTint,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
