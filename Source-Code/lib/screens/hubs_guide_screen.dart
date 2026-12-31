import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../data/disaster_seed_data.dart';
import '../providers/supply_share_provider.dart';
import '../utils/formatters.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Displays active distribution hubs and offline disaster-response protocols.
class HubsGuideScreen extends StatelessWidget {
  const HubsGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hubs & Protocols')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            const SectionHeader(title: 'Distribution Hubs'),
            const SizedBox(height: AppConstants.spaceSm),
            for (final hub in provider.hubs) ...[
              SupplyCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: AppConstants.skyBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                          ),
                          child: Icon(
                            Icons.warehouse_rounded,
                            size: 20,
                            color: colors.primary,
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceMd),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                hub.name,
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                '${hub.district} • ${hub.activeVolunteers} active volunteers',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        StatusBadge(
                          label: hub.status.label,
                          color: SupplyFormatters.hubStatusColor(hub.status, colors),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: (hub.capacityPercent / 100).clamp(0.0, 1.0),
                        minHeight: 7,
                        backgroundColor: colors.primaryContainer.withValues(alpha: 0.5),
                        color: AppConstants.skyBlue,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      'Storage utilization: ${hub.capacityPercent}% • Synced ${SupplyFormatters.relativeTime(hub.lastSyncedAt)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
            ],
            const SizedBox(height: AppConstants.spaceMd),
            const SectionHeader(title: 'Field Response Checklist'),
            const SizedBox(height: AppConstants.spaceSm),
            for (var i = 0; i < DisasterSeedData.protocols.length; i++) ...[
              _ProtocolTile(
                icon: _protocolIcon(i),
                title: DisasterSeedData.protocols[i].title,
                subtitle: DisasterSeedData.protocols[i].subtitle,
              ),
              const SizedBox(height: AppConstants.spaceMd),
            ],
          ],
        ),
      ),
    );
  }

  IconData _protocolIcon(int index) => switch (index) {
        0 => Icons.water_drop_rounded,
        1 => Icons.fact_check_rounded,
        _ => Icons.wifi_off_rounded,
      };
}

class _ProtocolTile extends StatelessWidget {
  const _ProtocolTile({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return SupplyCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppConstants.skyBlue.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(AppConstants.radiusSm),
            ),
            child: Icon(icon, size: 20, color: colors.primary),
          ),
          const SizedBox(width: AppConstants.spaceMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontSize: 15,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
