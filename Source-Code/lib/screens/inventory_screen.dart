import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/domain_enums.dart';
import '../models/supply_item.dart';
import '../providers/supply_share_provider.dart';
import '../screens/community_share_screen.dart';
import '../widgets/responsive_container.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';
import '../widgets/supply_item_card.dart';

/// Emergency supply inventory management screen with add, edit, delete, and stock tracking.
class InventoryScreen extends StatelessWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final items = provider.filteredSupplies;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Relief Inventory'),
        actions: [
          IconButton(
            tooltip: 'Community Share',
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const CommunityShareScreen(),
              ),
            ),
            icon: const Icon(Icons.volunteer_activism_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spaceSm),
            child: FilledButton.tonalIcon(
              onPressed: () => _showSupplyFormDialog(context, provider),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Supply'),
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spaceLg,
                AppConstants.spaceXs,
                AppConstants.spaceLg,
                AppConstants.spaceSm,
              ),
              child: SupplyCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceLg,
                  vertical: AppConstants.spaceMd,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${provider.supplies.length} Tracked Supplies • ${provider.totalStockUnits} Units',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            'Updated locally for offline-first coordination',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: '${provider.lowStockCount} Low',
                      color: provider.lowStockCount > 0
                          ? AppConstants.statusWarning
                          : AppConstants.statusSuccess,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spaceLg,
                0,
                AppConstants.spaceLg,
                AppConstants.spaceSm,
              ),
              child: TextField(
                decoration: const InputDecoration(
                  hintText: 'Search supplies or hub...',
                  prefixIcon: Icon(Icons.search_rounded),
                ),
                onChanged: provider.setSearchQuery,
              ),
            ),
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
                      selected: provider.selectedCategory == null,
                      onSelected: (_) => provider.setCategoryFilter(null),
                    ),
                  ),
                  for (final category in SupplyCategory.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppConstants.spaceSm),
                      child: FilterChip(
                        label: Text(category.label),
                        selected: provider.selectedCategory == category,
                        onSelected: (_) => provider.setCategoryFilter(
                          provider.selectedCategory == category ? null : category,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceSm),
            Expanded(
              child: items.isEmpty
                  ? const Center(child: Text('No matching supplies found.'))
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppConstants.spaceLg,
                        AppConstants.spaceXs,
                        AppConstants.spaceLg,
                        AppConstants.space2xl,
                      ),
                      itemCount: items.length,
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppConstants.spaceMd),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return SupplyItemCard(
                          item: item,
                          onAdjust: (delta) =>
                              provider.adjustSupplyQuantity(item.id, delta),
                          onEdit: () => _showSupplyFormDialog(
                            context,
                            provider,
                            existing: item,
                          ),
                          onDelete: () => _confirmDelete(
                            context,
                            provider,
                            item,
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SupplyShareProvider provider,
    SupplyItem item,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Supply Item'),
        content: Text('Remove "${item.name}" from inventory tracking?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppConstants.statusDanger,
              foregroundColor: AppConstants.pureWhite,
            ),
            onPressed: () async {
              await provider.deleteSupplyItem(item.id);
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSupplyFormDialog(
    BuildContext context,
    SupplyShareProvider provider, {
    SupplyItem? existing,
  }) async {
    final isEditing = existing != null;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final qtyCtrl = TextEditingController(
      text: existing != null ? '${existing.quantity}' : '50',
    );
    final minCtrl = TextEditingController(
      text: existing != null ? '${existing.minThreshold}' : '25',
    );
    final unitCtrl = TextEditingController(text: existing?.unit ?? 'units');
    final hubCtrl = TextEditingController(
      text: existing?.hubName ?? 'Central Civic Hub',
    );
    var selectedCategory = existing?.category ?? SupplyCategory.water;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isEditing ? 'Edit Relief Supply' : 'Add Relief Supply'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Item name'),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                DropdownButtonFormField<SupplyCategory>(
                  initialValue: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Category'),
                  items: SupplyCategory.values
                      .map((c) => DropdownMenuItem(value: c, child: Text(c.label)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedCategory = val);
                  },
                ),
                const SizedBox(height: AppConstants.spaceSm),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity'),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                TextField(
                  controller: minCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Minimum threshold'),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                TextField(
                  controller: unitCtrl,
                  decoration: const InputDecoration(labelText: 'Unit (e.g. kits, cans)'),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                TextField(
                  controller: hubCtrl,
                  decoration: const InputDecoration(labelText: 'Distribution hub'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                if (nameCtrl.text.trim().isEmpty) return;
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 0;
                final minThreshold = int.tryParse(minCtrl.text.trim()) ?? 25;
                if (isEditing) {
                  await provider.updateSupplyItem(
                    id: existing.id,
                    name: nameCtrl.text,
                    category: selectedCategory,
                    quantity: qty,
                    unit: unitCtrl.text,
                    minThreshold: minThreshold,
                    hubName: hubCtrl.text,
                  );
                } else {
                  await provider.addSupplyItem(
                    name: nameCtrl.text,
                    category: selectedCategory,
                    quantity: qty,
                    unit: unitCtrl.text,
                    minThreshold: minThreshold,
                    hubName: hubCtrl.text,
                  );
                }
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: Text(isEditing ? 'Update' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
