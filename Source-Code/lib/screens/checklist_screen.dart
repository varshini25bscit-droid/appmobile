import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../screens/hubs_guide_screen.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Interactive emergency preparedness checklist for responders and households.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final List<_ChecklistEntry> _items = [
    _ChecklistEntry(
      title: 'Water Purification & 20L Jerrycans',
      category: 'Hydration',
      checked: true,
    ),
    _ChecklistEntry(
      title: 'First-Aid Trauma Kit & Prescription Pack',
      category: 'Medical',
      checked: true,
    ),
    _ChecklistEntry(
      title: 'Hand-Crank / Solar Emergency Radio',
      category: 'Comms',
      checked: false,
    ),
    _ChecklistEntry(
      title: 'Thermal Blankets & Waterproof Tarp',
      category: 'Shelter',
      checked: true,
    ),
    _ChecklistEntry(
      title: 'High-Energy Rations (3-Day Supply)',
      category: 'Food',
      checked: false,
    ),
    _ChecklistEntry(
      title: 'Offline Hub Coordinates & ID Copies',
      category: 'Docs',
      checked: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final completed = _items.where((e) => e.checked).length;
    final progress = _items.isEmpty ? 0.0 : completed / _items.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Preparedness Checklist'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppConstants.spaceSm),
            child: TextButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const HubsGuideScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.hub_outlined, size: 18),
              label: const Text('Hubs'),
            ),
          ),
        ],
      ),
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.checklist_rounded,
                        color: AppConstants.skyBlue,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Kit Completion',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      StatusBadge(
                        label: '$completed / ${_items.length} Done',
                        color: completed == _items.length
                            ? AppConstants.statusSuccess
                            : AppConstants.skyBlue,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      color: AppConstants.skyBlue,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spaceXl),
            const SectionHeader(title: 'Essential Items'),
            const SizedBox(height: AppConstants.spaceSm),
            for (final item in _items) ...[
              SupplyCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceMd,
                  vertical: AppConstants.spaceSm,
                ),
                onTap: () => setState(() => item.checked = !item.checked),
                child: Row(
                  children: [
                    Checkbox(
                      value: item.checked,
                      onChanged: (val) =>
                          setState(() => item.checked = val ?? false),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  decoration: item.checked
                                      ? TextDecoration.lineThrough
                                      : null,
                                ),
                          ),
                          Text(
                            item.category,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceSm),
            ],
          ],
        ),
      ),
    );
  }
}

class _ChecklistEntry {
  _ChecklistEntry({
    required this.title,
    required this.category,
    required this.checked,
  });

  final String title;
  final String category;
  bool checked;
}
