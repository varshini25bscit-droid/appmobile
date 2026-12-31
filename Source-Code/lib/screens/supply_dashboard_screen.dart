import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/domain_enums.dart';
import '../providers/auth_provider.dart';
import '../providers/supply_share_provider.dart';
import '../routes/app_routes.dart';
import '../screens/community_share_screen.dart';
import '../screens/hubs_guide_screen.dart';
import '../screens/requests_screen.dart';
import '../utils/formatters.dart';
import '../widgets/disaster_category_section.dart';
import '../widgets/metric_card.dart';
import '../widgets/relief_request_card.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Impressive SupplyShare home dashboard with personalized greeting,
/// preparedness progress, quick actions, resource-sharing summary, and recent activity.
class SupplyDashboardScreen extends StatelessWidget {
  const SupplyDashboardScreen({
    super.key,
    required this.onNavigateTab,
  });

  final ValueChanged<int> onNavigateTab;

  String _greetingForHour(int hour) {
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final auth = AuthScope.of(context);
    final user = auth.currentUser;
    final colors = Theme.of(context).colorScheme;

    final greeting = _greetingForHour(DateTime.now().hour);
    final responderName = user?.fullName ?? 'Responder';
    final preparednessPercent = (provider.preparednessScore * 100).round();

    final urgentRequests = provider.requests
        .where((r) => r.status != RequestStatus.delivered)
        .take(2)
        .toList();

    final recentActivities = _buildRecentActivities(provider);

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
            // 1. Personalized Welcome Header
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
                        '$greeting, $responderName',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        user != null
                            ? '${AppConstants.appName} • ${user.role}'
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

            // 2. Emergency Preparedness Overview Hero Banner
            Container(
              padding: const EdgeInsets.all(AppConstants.space2xl),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    AppConstants.navyDeep,
                    AppConstants.navyPrimary,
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
                            ? 'EMERGENCY PREPAREDNESS OVERVIEW'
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
                  const SizedBox(height: AppConstants.spaceSm),
                  Text(
                    '${provider.hubs.length} staging hubs active • ${provider.totalStockUnits} relief units ready for rapid deployment.',
                    style: TextStyle(
                      color: AppConstants.pureWhite.withValues(alpha: 0.82),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceLg),
                  Wrap(
                    spacing: AppConstants.spaceSm,
                    runSpacing: AppConstants.spaceSm,
                    children: [
                      FilledButton.icon(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => const RequestsScreen(),
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppConstants.pureWhite,
                          foregroundColor: AppConstants.navyPrimary,
                        ),
                        icon: const Icon(Icons.sos_rounded, size: 18),
                        label: const Text('Review Requests'),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => onNavigateTab(2),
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
            const SizedBox(height: AppConstants.spaceLg),

            // 3. Preparedness Progress Card
            SupplyCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(9),
                        decoration: BoxDecoration(
                          color: AppConstants.skyBlue.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                        ),
                        child: const Icon(
                          Icons.shield_rounded,
                          size: 20,
                          color: AppConstants.skyBlue,
                        ),
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Preparedness Progress',
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            Text(
                              '${provider.healthyStockCount} of ${provider.supplies.length} supply lines above minimum threshold',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      StatusBadge(
                        label: '$preparednessPercent% Ready',
                        color: preparednessPercent >= 70
                            ? AppConstants.statusSuccess
                            : AppConstants.statusWarning,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: provider.preparednessScore,
                      minHeight: 9,
                      backgroundColor:
                          colors.primaryContainer.withValues(alpha: 0.5),
                      color: AppConstants.skyBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // 4. Quick Actions
            const SectionHeader(title: 'Quick Actions'),
            const SizedBox(height: AppConstants.spaceSm),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= AppConstants.tabletBreakpoint;
                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppConstants.spaceSm,
                  crossAxisSpacing: AppConstants.spaceSm,
                  childAspectRatio: isWide ? 2.5 : 2.3,
                  children: [
                    _QuickActionTile(
                      icon: Icons.volunteer_activism_rounded,
                      label: 'Community',
                      color: AppConstants.skyBlue,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const CommunityShareScreen(),
                        ),
                      ),
                    ),
                    _QuickActionTile(
                      icon: Icons.analytics_rounded,
                      label: 'Assessment',
                      color: AppConstants.statusWarning,
                      onTap: () => onNavigateTab(1),
                    ),
                    _QuickActionTile(
                      icon: Icons.checklist_rounded,
                      label: 'Checklist',
                      color: AppConstants.navyMuted,
                      onTap: () => onNavigateTab(3),
                    ),
                    _QuickActionTile(
                      icon: Icons.hub_rounded,
                      label: 'View Hubs',
                      color: AppConstants.statusSuccess,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const HubsGuideScreen(),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // 5. Disaster Categories & Preparedness Guidance
            const SectionHeader(title: 'Disaster Categories'),
            const SizedBox(height: AppConstants.spaceSm),
            DisasterCategorySection(
              onOpenChecklist: () => onNavigateTab(3),
              onOpenResources: () => onNavigateTab(2),
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // 6. Resource-Sharing Summary
            const SectionHeader(title: 'Resource-Sharing Summary'),
            const SizedBox(height: AppConstants.spaceSm),
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide =
                    constraints.maxWidth >= AppConstants.tabletBreakpoint;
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

            // 6. Priority Field Requests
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

            const SizedBox(height: AppConstants.spaceMd),

            // 7. Recent Activities
            const SectionHeader(title: 'Recent Activities'),
            const SizedBox(height: AppConstants.spaceSm),
            SupplyCard(
              child: Column(
                children: [
                  for (var i = 0; i < recentActivities.length; i++) ...[
                    _ActivityRow(item: recentActivities[i]),
                    if (i < recentActivities.length - 1)
                      const Divider(height: AppConstants.spaceLg),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),

            // 8. Information Card
            SupplyCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppConstants.skyBlueTint,
                      borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                    ),
                    child: const Icon(
                      Icons.tips_and_updates_rounded,
                      color: AppConstants.navyPrimary,
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Community Resource Sharing Tip',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Prioritize potable water and trauma kits for shelters with >200 evacuees, and log every dispatch offline so nearby hubs stay balanced.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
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

  List<_ActivityItem> _buildRecentActivities(SupplyShareProvider provider) {
    final activities = <_ActivityItem>[];
    for (final req in provider.requests.take(2)) {
      activities.add(
        _ActivityItem(
          icon: req.status == RequestStatus.delivered
              ? Icons.check_circle_outline_rounded
              : Icons.local_shipping_outlined,
          color: req.status == RequestStatus.delivered
              ? AppConstants.statusSuccess
              : AppConstants.skyBlue,
          title: '${req.status.label}: ${req.title}',
          subtitle: '${req.location} • ${req.quantityNeeded} ${req.unit}',
          timeLabel: SupplyFormatters.relativeTime(req.createdAt),
        ),
      );
    }
    for (final sup in provider.supplies.take(2)) {
      activities.add(
        _ActivityItem(
          icon: SupplyFormatters.categoryIcon(sup.category),
          color: sup.isLowStock
              ? AppConstants.statusWarning
              : AppConstants.navyMuted,
          title: 'Stock updated: ${sup.name}',
          subtitle: '${sup.quantity} ${sup.unit} at ${sup.hubName}',
          timeLabel: SupplyFormatters.relativeTime(sup.updatedAt),
        ),
      );
    }
    return activities;
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SupplyCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spaceMd,
        vertical: AppConstants.spaceSm,
      ),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: AppConstants.spaceSm),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityItem {
  const _ActivityItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.timeLabel,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String timeLabel;
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.item});

  final _ActivityItem item;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: item.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(item.icon, size: 18, color: item.color),
        ),
        const SizedBox(width: AppConstants.spaceMd),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                item.subtitle,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: AppConstants.spaceSm),
        Text(
          item.timeLabel,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
