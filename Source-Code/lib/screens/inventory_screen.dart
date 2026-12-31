import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/domain_enums.dart';
import '../providers/supply_share_provider.dart';
import '../widgets/responsive_container.dart';
import '../widgets/supply_item_card.dart';

/// Relief inventory screen with category filters, search, and stock adjustments.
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
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spaceSm),
            child: IconButton.filledTonal(
              tooltip: 'Add supply item',
              onPressed: () => _showAddSupplyDialog(context, provider),
              icon: const Icon(Icons.add_rounded),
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
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddSupplyDialog(
    BuildContext context,
    SupplyShareProvider provider,
  ) async {
    final nameCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '50');
    final unitCtrl = TextEditingController(text: 'units');
    final hubCtrl = TextEditingController(text: 'Central Civic Hub');
    var selectedCategory = SupplyCategory.water;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Relief Supply'),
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
                  decoration: const InputDecoration(labelText: 'Initial quantity'),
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
                await provider.addSupplyItem(
                  name: nameCtrl.text,
                  category: selectedCategory,
                  quantity: qty,
                  unit: unitCtrl.text,
                  minThreshold: 25,
                  hubName: hubCtrl.text,
                );
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
