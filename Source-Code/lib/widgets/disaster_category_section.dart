import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../data/disaster_categories_data.dart';
import '../models/disaster_category.dart';
import 'status_badge.dart';
import 'supply_card.dart';

/// Interactive disaster category selector with live preparedness guidance.
class DisasterCategorySection extends StatefulWidget {
  const DisasterCategorySection({
    super.key,
    this.onOpenChecklist,
    this.onOpenResources,
  });

  final VoidCallback? onOpenChecklist;
  final VoidCallback? onOpenResources;

  @override
  State<DisasterCategorySection> createState() =>
      _DisasterCategorySectionState();
}

class _DisasterCategorySectionState extends State<DisasterCategorySection> {
  String _selectedId = DisasterCategoriesData.categories.first.id;

  DisasterCategoryItem get _selectedCategory =>
      DisasterCategoriesData.categories.firstWhere(
        (c) => c.id == _selectedId,
        orElse: () => DisasterCategoriesData.categories.first,
      );

  @override
  Widget build(BuildContext context) {
    final categories = DisasterCategoriesData.categories;
    final selected = _selectedCategory;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= AppConstants.tabletBreakpoint;
            return GridView.builder(
              itemCount: categories.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isWide ? 3 : 2,
                mainAxisSpacing: AppConstants.spaceSm,
                crossAxisSpacing: AppConstants.spaceSm,
                childAspectRatio: isWide ? 2.1 : 1.55,
              ),
              itemBuilder: (context, index) {
                final item = categories[index];
                final isSelected = item.id == _selectedId;
                final borderRadius = BorderRadius.circular(AppConstants.radiusMd);

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? (isDark
                            ? AppConstants.navyMuted
                            : AppConstants.skyBlueTint.withValues(alpha: 0.65))
                        : (isDark
                            ? const Color(0xFF0F2236)
                            : AppConstants.pureWhite),
                    borderRadius: borderRadius,
                    border: Border.all(
                      color: isSelected
                          ? AppConstants.skyBlue
                          : (isDark
                              ? const Color(0xFF1D3854)
                              : AppConstants.borderSubtle),
                      width: isSelected ? 1.8 : 1.0,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppConstants.navyPrimary
                            .withValues(alpha: isSelected ? 0.12 : 0.04),
                        blurRadius: isSelected ? 14 : 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: borderRadius,
                    child: InkWell(
                      borderRadius: borderRadius,
                      onTap: () => setState(() => _selectedId = item.id),
                      child: Padding(
                        padding: const EdgeInsets.all(AppConstants.spaceMd),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    color: item.accentColor.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    item.icon,
                                    size: 18,
                                    color: item.accentColor,
                                  ),
                                ),
                                const Spacer(),
                                if (isSelected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: AppConstants.skyBlue,
                                  ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleMedium
                                      ?.copyWith(fontSize: 14),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  item.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontSize: 11.5),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
        const SizedBox(height: AppConstants.spaceMd),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: SupplyCard(
            key: ValueKey(selected.id),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: selected.accentColor.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                      ),
                      child: Icon(
                        selected.icon,
                        size: 20,
                        color: selected.accentColor,
                      ),
                    ),
                    const SizedBox(width: AppConstants.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${selected.name} Preparedness',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          Text(
                            selected.description,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    StatusBadge(
                      label: 'Active Guide',
                      color: selected.accentColor,
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.spaceMd),
                Text(
                  selected.preparednessSummary,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: AppConstants.spaceSm),
                for (final step in selected.preparednessSteps)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Icon(
                            Icons.check_circle_outline_rounded,
                            size: 15,
                            color: AppConstants.skyBlue,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            step,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (widget.onOpenChecklist != null ||
                    widget.onOpenResources != null) ...[
                  const SizedBox(height: AppConstants.spaceSm),
                  Wrap(
                    spacing: AppConstants.spaceSm,
                    runSpacing: AppConstants.spaceSm,
                    children: [
                      if (widget.onOpenChecklist != null)
                        FilledButton.tonalIcon(
                          onPressed: widget.onOpenChecklist,
                          icon: const Icon(Icons.checklist_rounded, size: 17),
                          label: const Text('Open Checklist'),
                        ),
                      if (widget.onOpenResources != null)
                        OutlinedButton.icon(
                          onPressed: widget.onOpenResources,
                          icon: const Icon(Icons.inventory_2_outlined, size: 17),
                          label: const Text('View Resources'),
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
