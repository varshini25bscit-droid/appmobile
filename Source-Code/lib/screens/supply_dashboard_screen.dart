import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/domain_enums.dart';
import '../providers/auth_provider.dart';
import '../providers/supply_share_provider.dart';
import '../routes/app_routes.dart';
import '../widgets/metric_card.dart';
import '../widgets/relief_request_card.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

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
    final auth = AuthScope.of(context);
    final user = auth.currentUser;
    final urgentRequests = provider.requests
        .where((r) => r.status != RequestStatus.delivered)
        .take(2)
        .toList();

    return SafeArea(
      child: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceXl,
            AppConstants.spaceLg,
            AppConstants.spaceXl,
            AppConstants.space2xl,
          ),
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppConstants.navyPrimary,
                    borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                  ),
                  child: const Icon(
                    Icons.volunteer_activism_rounded,
                    color: AppConstants.skyBlueBright,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      Text(
                        user != null
                            ? '${user.fullName} • ${user.role}'
                            : AppConstants.appTagline,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const StatusBadge(
                  label: 'Offline Ready',
                  color: AppConstants.statusSuccess,
                  icon: Icons.offline_pin_rounded,
                ),
                const SizedBox(width: AppConstants.spaceSm),
                IconButton.outlined(
                  tooltip: 'Sign out',
                  onPressed: () async {
                    await auth.logout();
                    if (!context.mounted) return;
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      AppRoutes.login,
                      (_) => false,
                    );
                  },
                  icon: const Icon(Icons.logout_rounded, size: 18),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceXl),
            Container(
              padding: const EdgeInsets.all(AppConstants.space2xl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppConstants.navyPrimary,
                    AppConstants.navyMuted,
                    AppConstants.skyBlue,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusXl),
                boxShadow: [
                  BoxShadow(
                    color: AppConstants.navyPrimary.withValues(alpha: 0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        provider.criticalRequestsCount > 0
                            ? Icons.campaign_rounded
                            : Icons.verified_user_rounded,
                        color: AppConstants.skyBlueTint,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        provider.criticalRequestsCount > 0
                            ? 'ACTIVE CRITICAL ALERT'
                            : 'OPERATIONS STATUS',
                        style: const TextStyle(
                          color: AppConstants.skyBlueTint,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    provider.criticalRequestsCount > 0
                        ? '${provider.criticalRequestsCount} critical field request(s) awaiting dispatch'
                        : 'All critical relief requests are currently covered',
                    style: const TextStyle(
                      color: AppConstants.pureWhite,
                      fontSize: 21,
                      height: 1.25,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  Wrap(
                    spacing: AppConstants.spaceSm,
                    runSpacing: AppConstants.spaceSm,
                    children: [
                      FilledButton.icon(
                        onPressed: () => onNavigateTab(2),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppConstants.pureWhite,
                          foregroundColor: AppConstants.navyPrimary,
                        ),
                        icon: const Icon(Icons.sos_rounded, size: 18),
                        label: const Text('Review Requests'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => onNavigateTab(1),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppConstants.pureWhite,
                          side: const BorderSide(color: Colors.white54),
                        ),
                        icon: const Icon(Icons.inventory_2_outlined, size: 18),
                        label: const Text('Manage Stock'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= AppConstants.tabletBreakpoint;
                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppConstants.spaceMd,
                  crossAxisSpacing: AppConstants.spaceMd,
                  childAspectRatio: isWide ? 1.15 : 1.25,
                  children: [
                    MetricCard(
                      label: 'Total Relief Units',
                      value: '${provider.totalStockUnits}',
                      icon: Icons.inventory_2_rounded,
                      accentColor: AppConstants.skyBlue,
                      onTap: () => onNavigateTab(1),
                    ),
                    MetricCard(
                      label: 'Active Requests',
                      value: '${provider.activeRequestsCount}',
                      icon: Icons.local_shipping_rounded,
                      accentColor: AppConstants.statusWarning,
                      onTap: () => onNavigateTab(2),
                    ),
                    MetricCard(
                      label: 'Low Stock Alerts',
                      value: '${provider.lowStockCount}',
                      icon: Icons.warning_amber_rounded,
                      accentColor: AppConstants.statusDanger,
                      onTap: () => onNavigateTab(1),
                    ),
                    MetricCard(
                      label: 'Active Hubs',
                      value: '${provider.hubs.length}',
                      icon: Icons.hub_rounded,
                      accentColor: AppConstants.statusSuccess,
                      onTap: () => onNavigateTab(3),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.space2xl),
            SectionHeader(
              title: 'Priority Field Requests',
              actionLabel: 'View all',
              onAction: () => onNavigateTab(2),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            if (urgentRequests.isEmpty)
              const SupplyCard(
                child: Text('No pending field requests.'),
              )
            else
              for (final req in urgentRequests) ...[
                ReliefRequestCard(
                  request: req,
                  onAdvanceStatus: () => provider.advanceRequestStatus(req.id),
                ),
                const SizedBox(height: AppConstants.spaceMd),
              ],
          ],
        ),
      ),
    );
  }
}
