import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/domain_enums.dart';
import '../models/community_listing.dart';
import '../providers/auth_provider.dart';
import '../providers/supply_share_provider.dart';
import '../utils/formatters.dart';
import '../widgets/responsive_container.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Community supply-sharing board for creating and browsing local resource listings.
class CommunityShareScreen extends StatelessWidget {
  const CommunityShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final listings = provider.filteredCommunityListings;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Share'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spaceSm),
            child: FilledButton.tonalIcon(
              onPressed: () => _showCreateListingDialog(context, provider),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Share Resource'),
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.spaceLg),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: AppConstants.spaceSm),
                    child: FilterChip(
                      label: const Text('All'),
                      selected: provider.selectedAvailability == null,
                      onSelected: (_) => provider.setAvailabilityFilter(null),
                    ),
                  ),
                  for (final status in ListingAvailability.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppConstants.spaceSm),
                      child: FilterChip(
                        label: Text(status.label),
                        selected: provider.selectedAvailability == status,
                        onSelected: (_) => provider.setAvailabilityFilter(
                          provider.selectedAvailability == status ? null : status,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Expanded(
              child: listings.isEmpty
                  ? const Center(
                      child: Text('No community listings match this filter.'),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                        AppConstants.spaceLg,
                        AppConstants.space2xl,
                      ),
                      itemCount: listings.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppConstants.spaceMd),
                      itemBuilder: (context, index) {
                        final item = listings[index];
                        return _CommunityListingCard(
                          listing: item,
                          onCycleStatus: () =>
                              provider.cycleListingAvailability(item.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateListingDialog(
    BuildContext context,
    SupplyShareProvider provider,
  ) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '10');
    final unitCtrl = TextEditingController(text: 'packs');
    final descCtrl = TextEditingController();
    final locationCtrl = TextEditingController(text: 'Community Center');
    var availability = ListingAvailability.available;
    final donorName = AuthScope.of(context).currentUser?.fullName ?? 'Responder';

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Create Resource Listing'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Resource name'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  TextFormField(
                    controller: qtyCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                    validator: (v) {
                      final n = int.tryParse(v?.trim() ?? '');
                      if (n == null || n <= 0) return 'Enter a valid quantity';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  TextFormField(
                    controller: unitCtrl,
                    decoration: const InputDecoration(labelText: 'Unit (e.g. cases, kits)'),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  TextFormField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Description'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Required' : null,
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  DropdownButtonFormField<ListingAvailability>(
                    initialValue: availability,
                    decoration: const InputDecoration(labelText: 'Availability status'),
                    items: ListingAvailability.values
                        .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => availability = val);
                    },
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  TextFormField(
                    controller: locationCtrl,
                    decoration: const InputDecoration(labelText: 'Pickup location'),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (!(formKey.currentState?.validate() ?? false)) return;
                await provider.addCommunityListing(
                  resourceName: nameCtrl.text,
                  quantity: int.parse(qtyCtrl.text.trim()),
                  unit: unitCtrl.text,
                  description: descCtrl.text,
                  availability: availability,
                  donorName: donorName,
                  location: locationCtrl.text,
                );
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: const Text('Publish'),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommunityListingCard extends StatelessWidget {
  const _CommunityListingCard({
    required this.listing,
    required this.onCycleStatus,
  });

  final CommunityListing listing;
  final VoidCallback onCycleStatus;

  Color _statusColor(ListingAvailability status) => switch (status) {
        ListingAvailability.available => AppConstants.statusSuccess,
        ListingAvailability.limited => AppConstants.statusWarning,
        ListingAvailability.claimed => AppConstants.textSecondary,
      };

  @override
  Widget build(BuildContext context) {
    final badgeColor = _statusColor(listing.availability);

    return SupplyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: listing.availability.label,
                color: badgeColor,
              ),
              const SizedBox(width: AppConstants.spaceSm),
              StatusBadge(
                label: '${listing.quantity} ${listing.unit}',
                color: AppConstants.skyBlue,
              ),
              const Spacer(),
              Text(
                SupplyFormatters.relativeTime(listing.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Text(
            listing.resourceName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            listing.description,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${listing.donorName} • ${listing.location}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              FilledButton.tonal(
                onPressed: onCycleStatus,
                child: Text(
                  listing.availability == ListingAvailability.claimed
                      ? 'Reopen'
                      : 'Update Status',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
