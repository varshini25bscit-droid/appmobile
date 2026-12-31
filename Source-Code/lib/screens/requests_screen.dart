import 'package:material_ui/material_ui.dart';

import '../constants/domain_enums.dart';
import '../providers/supply_share_provider.dart';
import '../widgets/relief_request_card.dart';

/// Field requests screen for triaging, dispatching, and logging emergency needs.
class RequestsScreen extends StatelessWidget {
  const RequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final requests = provider.filteredRequests;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Field Requests'),
        actions: [
          IconButton(
            tooltip: 'New relief request',
            onPressed: () => _showNewRequestDialog(context, provider),
            icon: const Icon(Icons.add_alert_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All Urgencies'),
                    selected: provider.selectedUrgency == null,
                    onSelected: (_) => provider.setUrgencyFilter(null),
                  ),
                ),
                for (final urgency in UrgencyLevel.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(urgency.label),
                      selected: provider.selectedUrgency == urgency,
                      onSelected: (_) => provider.setUrgencyFilter(
                        provider.selectedUrgency == urgency ? null : urgency,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: requests.isEmpty
                ? const Center(child: Text('No requests match this filter.'))
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                    itemCount: requests.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final req = requests[index];
                      return ReliefRequestCard(
                        request: req,
                        onAdvanceStatus: () =>
                            provider.advanceRequestStatus(req.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _showNewRequestDialog(
    BuildContext context,
    SupplyShareProvider provider,
  ) async {
    final titleCtrl = TextEditingController();
    final locationCtrl = TextEditingController();
    final qtyCtrl = TextEditingController(text: '40');
    final unitCtrl = TextEditingController(text: 'units');
    final requesterCtrl = TextEditingController();
    var selectedCategory = SupplyCategory.water;
    var selectedUrgency = UrgencyLevel.high;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Log Field Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Needed supplies'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: locationCtrl,
                  decoration: const InputDecoration(labelText: 'Shelter / Sector'),
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 8),
                DropdownButtonFormField<UrgencyLevel>(
                  initialValue: selectedUrgency,
                  decoration: const InputDecoration(labelText: 'Urgency'),
                  items: UrgencyLevel.values
                      .map((u) => DropdownMenuItem(value: u, child: Text(u.label)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => selectedUrgency = val);
                  },
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Quantity needed'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: unitCtrl,
                  decoration: const InputDecoration(labelText: 'Unit'),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: requesterCtrl,
                  decoration: const InputDecoration(labelText: 'Requester name'),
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
                if (titleCtrl.text.trim().isEmpty ||
                    locationCtrl.text.trim().isEmpty) {
                  return;
                }
                final qty = int.tryParse(qtyCtrl.text.trim()) ?? 1;
                await provider.createReliefRequest(
                  title: titleCtrl.text,
                  location: locationCtrl.text,
                  category: selectedCategory,
                  quantityNeeded: qty,
                  unit: unitCtrl.text,
                  urgency: selectedUrgency,
                  requesterName: requesterCtrl.text,
                );
                if (dialogContext.mounted) Navigator.of(dialogContext).pop();
              },
              child: const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}
