import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Centers content cleanly on tablets and large displays while staying full-width on phones.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppConstants.maxContentWidth),
        child: child,
      ),
    );
  }
}
