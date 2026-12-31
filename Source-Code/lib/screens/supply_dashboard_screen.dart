import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/domain_enums.dart';
import '../providers/supply_share_provider.dart';
import '../widgets/metric_card.dart';
import '../widgets/relief_request_card.dart';

/// Disaster relief command dashboard showing live KPIs, alerts, and urgent requests.
class SupplyDashboardScreen extends StatelessWidget {
  const SupplyDashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final colors = Theme.of(context).colorScheme;
    final urgentRequests = provider.requests
        .where((r) => r.status != RequestStatus.delivered)
        .take(2)
        .toList();

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppConstants.appName,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppConstants.appTagline,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF15803D).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.offline_pin_outlined, size: 16, color: Color(0xFF15803D)),
                    SizedBox(width: 4),
                    Text(
                      'Offline Ready',
                      style: TextStyle(
                        color: Color(0xFF15803D),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [colors.primary, colors.tertiary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AppConstants.radiusXl),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.criticalRequestsCount > 0
                      ? 'ACTIVE CRITICAL ALERT'
                      : 'OPERATIONS STATUS',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  provider.criticalRequestsCount > 0
                      ? '${provider.criticalRequestsCount} critical field request(s) awaiting dispatch'
                      : 'All critical relief requests are currently covered',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () => onNavigateTab(2),
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: colors.primary,
                      ),
                      icon: const Icon(Icons.sos_outlined),
                      label: const Text('Review Requests'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => onNavigateTab(1),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white54),
                      ),
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: const Text('Manage Stock'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.35,
            children: [
              MetricCard(
                label: 'Total Relief Units',
                value: '${provider.totalStockUnits}',
                icon: Icons.inventory_2_outlined,
                onTap: () => onNavigateTab(1),
              ),
              MetricCard(
                label: 'Active Requests',
                value: '${provider.activeRequestsCount}',
                icon: Icons.local_shipping_outlined,
                accentColor: const Color(0xFFD97706),
                onTap: () => onNavigateTab(2),
              ),
              MetricCard(
                label: 'Low Stock Alerts',
                value: '${provider.lowStockCount}',
                icon: Icons.warning_amber_rounded,
                accentColor: colors.error,
                onTap: () => onNavigateTab(1),
              ),
              MetricCard(
                label: 'Active Hubs',
                value: '${provider.hubs.length}',
                icon: Icons.hub_outlined,
                accentColor: const Color(0xFF15803D),
                onTap: () => onNavigateTab(3),
              ),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Text(
                'Priority Field Requests',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => onNavigateTab(2),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (urgentRequests.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('No pending field requests.'),
              ),
            )
          else
            for (final req in urgentRequests) ...[
              ReliefRequestCard(
                request: req,
                onAdvanceStatus: () => provider.advanceRequestStatus(req.id),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
