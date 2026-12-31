import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../theme/supply_share_theme.dart';

/// Unified rounded card container with subtle shadow and optional tap ripple.
class SupplyCard extends StatelessWidget {
  const SupplyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppConstants.spaceLg),
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(AppConstants.radiusLg);
    return Container(
      decoration: SupplyShareTheme.elevatedCardDecoration(context),
      child: Material(
        color: Colors.transparent,
        borderRadius: borderRadius,
        child: InkWell(
          borderRadius: borderRadius,
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
