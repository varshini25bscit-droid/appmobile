import 'package:material_ui/material_ui.dart';

import '../providers/supply_share_provider.dart';
import '../utils/formatters.dart';
import '../widgets/status_badge.dart';

/// Displays active distribution hubs and offline disaster-response protocols.
class HubsGuideScreen extends StatelessWidget {
  const HubsGuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Hubs & Protocols')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Text(
            'Distribution Hubs',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          for (final hub in provider.hubs) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            hub.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        StatusBadge(
                          label: hub.status.label,
                          color: SupplyFormatters.hubStatusColor(hub.status, colors),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${hub.district} • ${hub.activeVolunteers} active volunteers',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(
                      value: (hub.capacityPercent / 100).clamp(0.0, 1.0),
                      minHeight: 6,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Storage utilization: ${hub.capacityPercent}% • Synced ${SupplyFormatters.relativeTime(hub.lastSyncedAt)}',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 12),
          Text(
            'Field Response Checklist',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 10),
          const _ProtocolTile(
            icon: Icons.water_drop_outlined,
            title: '1. Prioritize Potable Water & Medical Triage',
            subtitle: 'Allocate minimum 3L/person/day before non-essential cargo.',
          ),
          const _ProtocolTile(
            icon: Icons.fact_check_outlined,
            title: '2. Verify Hub Stock Before Dispatch',
            subtitle: 'Deduct units immediately on dispatch to prevent double-booking.',
          ),
          const _ProtocolTile(
            icon: Icons.wifi_off_outlined,
            title: '3. Offline-First Field Logging',
            subtitle: 'All updates persist locally on-device when cellular networks drop.',
          ),
        ],
      ),
    );
  }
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
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: colors.secondaryContainer,
          foregroundColor: colors.onSecondaryContainer,
          child: Icon(icon, size: 20),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
      ),
    );
  }
}
