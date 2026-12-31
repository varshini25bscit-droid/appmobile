import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import '../providers/supply_share_provider.dart';
import '../routes/app_routes.dart';
import '../screens/community_share_screen.dart';
import '../screens/hubs_guide_screen.dart';
import '../screens/requests_screen.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Responder profile, operational summary, and session management screen.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.of(context);
    final supplyProvider = SupplyShareScope.of(context);
    final user = auth.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Responder Profile')),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spaceLg,
            AppConstants.spaceSm,
            AppConstants.spaceLg,
            AppConstants.space2xl,
          ),
          children: [
            SupplyCard(
              padding: const EdgeInsets.all(AppConstants.spaceXl),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: AppConstants.navyPrimary,
                    foregroundColor: AppConstants.skyBlueTint,
                    child: Text(
                      (user?.fullName.isNotEmpty ?? false)
                          ? user!.fullName[0].toUpperCase()
                          : 'R',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spaceLg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Field Responder',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          user?.email ?? 'offline@supplyshare.org',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        const SizedBox(height: 8),
                        StatusBadge(
                          label: user?.role ?? 'Field Coordinator',
                          color: AppConstants.skyBlue,
                          icon: Icons.badge_outlined,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            const SectionHeader(title: 'Field Operations'),
            const SizedBox(height: AppConstants.spaceSm),
            SupplyCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const RequestsScreen()),
              ),
              child: Row(
                children: [
                  const Icon(Icons.sos_rounded, color: AppConstants.statusWarning),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Text(
                      'Field Requests (${supplyProvider.activeRequestsCount} active)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            SupplyCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const CommunityShareScreen(),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.volunteer_activism_rounded,
                    color: AppConstants.statusSuccess,
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Text(
                      'Community Share (${supplyProvider.communityListings.length} listings)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            SupplyCard(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const HubsGuideScreen()),
              ),
              child: Row(
                children: [
                  const Icon(Icons.hub_rounded, color: AppConstants.skyBlue),
                  const SizedBox(width: AppConstants.spaceMd),
                  Expanded(
                    child: Text(
                      'Distribution Hubs (${supplyProvider.hubs.length} online)',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.space2xl),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppConstants.statusDanger,
                foregroundColor: AppConstants.pureWhite,
              ),
              onPressed: () async {
                await auth.logout();
                if (!context.mounted) return;
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (_) => false,
                );
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out'),
            ),
          ],
        ),
      ),
    );
  }
}
