import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../providers/supply_share_provider.dart';
import '../screens/hubs_guide_screen.dart';
import '../widgets/responsive_container.dart';
import '../widgets/section_header.dart';
import '../widgets/status_badge.dart';
import '../widgets/supply_card.dart';

/// Interactive emergency preparedness checklist synced with assessment follow-ups.
class ChecklistScreen extends StatelessWidget {
  const ChecklistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = SupplyShareScope.of(context);
    final items = provider.checklist;
    final completed = items.where((e) => e.checked).length;
    final progress = items.isEmpty ? 0.0 : completed / items.length;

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
                        label: '$completed / ${items.length} Done',
                        color: completed == items.length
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
            for (final item in items) ...[
              SupplyCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceMd,
                  vertical: AppConstants.spaceSm,
                ),
                onTap: () => provider.toggleChecklistItem(item.id),
                child: Row(
                  children: [
                    Checkbox(
                      value: item.checked,
                      onChanged: (_) => provider.toggleChecklistItem(item.id),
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
                    if (item.isPriority && !item.checked)
                      const StatusBadge(
                        label: 'Priority',
                        color: AppConstants.statusWarning,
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
