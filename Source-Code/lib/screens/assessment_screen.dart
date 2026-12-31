import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../providers/supply_share_provider.dart';
import '../screens/requests_screen.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Interactive disaster preparedness and shelter readiness assessment screen.
class AssessmentScreen extends StatefulWidget {
  const AssessmentScreen({super.key});

  @override
  State<AssessmentScreen> createState() => _AssessmentScreenState();
}

class _AssessmentScreenState extends State<AssessmentScreen> {
  final Map<String, bool> _criteria = {
    '72-hour potable water reserve (3L/person/day)': true,
    'Trauma & first-aid kits stocked and sealed': true,
    'Backup solar power & emergency radio tested': false,
    'Evacuation routes & shelter capacity verified': true,
    'Emergency dry rations & infant formula available': false,
  };

  int get _completedCount => _criteria.values.where((v) => v).length;
  double get _score => _criteria.isEmpty ? 0 : _completedCount / _criteria.length;

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final percent = (_score * 100).round();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Readiness Assessment'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spaceSm),
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const RequestsScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.sos_rounded, size: 18),
              label: Text('Requests (${provider.activeRequestsCount})'),
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.spaceXl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppConstants.navyPrimary, AppConstants.skyBlue],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusXl),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.analytics_rounded,
                        color: AppConstants.skyBlueTint,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'SHELTER READINESS SCORE',
                        style: TextStyle(
                          color: AppConstants.skyBlueTint,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.8,
                        ),
                      ),
                      const Spacer(),
                      StatusBadge(
                        label: '$percent%',
                        color: AppConstants.pureWhite,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Text(
                    percent >= 80
                        ? 'High Readiness — Ready for Rapid Response'
                        : 'Moderate Readiness — Action Recommended',
                    style: const TextStyle(
                      color: AppConstants.pureWhite,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: _score,
                      minHeight: 8,
                      backgroundColor: AppConstants.pureWhite.withValues(alpha: 0.25),
                      color: AppConstants.pureWhite,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            const SectionHeader(title: 'Core Assessment Criteria'),
            const SizedBox(height: AppConstants.spaceSm),
            for (final entry in _criteria.entries) ...[
              SupplyCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceMd,
                  vertical: AppConstants.spaceSm,
                ),
                onTap: () => setState(() {
                  _criteria[entry.key] = !entry.value;
                }),
                child: Row(
                  children: [
                    Checkbox(
                      value: entry.value,
                      onChanged: (val) => setState(() {
                        _criteria[entry.key] = val ?? false;
                      }),
                    ),
                    Expanded(
                      child: Text(
                        entry.key,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Icon(
                      entry.value
                          ? Icons.verified_rounded
                          : Icons.pending_outlined,
                      color: entry.value
                          ? AppConstants.statusSuccess
                          : colors.onSurfaceVariant,
                      size: 20,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
            ],
          ],
        ),
      ),
    );
  }
}
