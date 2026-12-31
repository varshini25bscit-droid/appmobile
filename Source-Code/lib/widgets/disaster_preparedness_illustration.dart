import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';

/// Custom vector-style disaster preparedness and resource-sharing illustration.
class DisasterPreparednessIllustration extends StatelessWidget {
  const DisasterPreparednessIllustration({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final height = compact ? 156.0 : 280.0;

    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppConstants.navyDeep,
            AppConstants.navyPrimary,
            AppConstants.navyMuted,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        border: Border.all(
          color: AppConstants.skyBlueBright.withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: AppConstants.navyPrimary.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _ReliefNetworkPainter(),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(compact ? AppConstants.spaceLg : AppConstants.space2xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppConstants.pureWhite.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: AppConstants.skyBlueBright.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.hub_rounded,
                          size: 14,
                          color: AppConstants.skyBlueBright,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'RAPID RELIEF NETWORK',
                          style: TextStyle(
                            color: AppConstants.skyBlueTint,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: _NodePill(
                          icon: Icons.water_drop_rounded,
                          label: 'Water',
                          compact: compact,
                        ),
                      ),
                      Expanded(
                        child: _NodePill(
                          icon: Icons.medical_services_rounded,
                          label: 'Medical',
                          compact: compact,
                        ),
                      ),
                      Expanded(
                        child: _NodePill(
                          icon: Icons.night_shelter_rounded,
                          label: 'Shelter',
                          compact: compact,
                        ),
                      ),
                      Expanded(
                        child: _NodePill(
                          icon: Icons.local_shipping_rounded,
                          label: 'Dispatch',
                          compact: compact,
                        ),
                      ),
                    ],
                  ),
                  if (!compact)
                    Text(
                      'Coordinating life-saving supplies across shelters, clinics, and staging hubs—even offline.',
                      style: TextStyle(
                        color: AppConstants.pureWhite.withValues(alpha: 0.85),
                        fontSize: 13.5,
                        height: 1.45,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NodePill extends StatelessWidget {
  const _NodePill({
    required this.icon,
    required this.label,
    required this.compact,
  });

  final IconData icon;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: EdgeInsets.all(compact ? 10 : 14),
          decoration: BoxDecoration(
            color: AppConstants.skyBlue.withValues(alpha: 0.22),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppConstants.skyBlueBright.withValues(alpha: 0.5),
              width: 1.4,
            ),
          ),
          child: Icon(
            icon,
            size: compact ? 20 : 24,
            color: AppConstants.pureWhite,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(
            color: AppConstants.skyBlueTint,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ReliefNetworkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = AppConstants.skyBlueBright.withValues(alpha: 0.14)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final glowPaint = Paint()
      ..color = AppConstants.skyBlue.withValues(alpha: 0.12)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(size.width * 0.85, size.height * 0.22), 68, glowPaint);
    canvas.drawCircle(Offset(size.width * 0.15, size.height * 0.82), 54, glowPaint);

    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.55)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.28,
        size.width * 0.52,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.72,
        size.height * 0.76,
        size.width * 0.9,
        size.height * 0.45,
      );

    canvas.drawPath(path, linePaint);
    canvas.drawCircle(Offset(size.width * 0.52, size.height * 0.52), 44, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
