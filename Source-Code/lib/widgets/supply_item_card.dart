import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../models/supply_item.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';
import 'supply_card.dart';

/// Displays an inventory supply item with stock progress, edit/delete actions, and +/- controls.
class SupplyItemCard extends StatelessWidget {
  const SupplyItemCard({
    super.key,
    required this.item,
    required this.onAdjust,
    this.onEdit,
    this.onDelete,
  });

  final SupplyItem item;
  final ValueChanged<int> onAdjust;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final stockColor = item.isOutOfStock
        ? AppConstants.statusDanger
        : item.isLowStock
            ? AppConstants.statusWarning
            : AppConstants.statusSuccess;

    return SupplyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppConstants.skyBlue.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                ),
                child: Icon(
                  SupplyFormatters.categoryIcon(item.category),
                  size: 22,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: AppConstants.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.hubName} • ${item.category.label}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              if (item.isLowStock)
                StatusBadge(
                  label: item.isOutOfStock ? 'Out' : 'Low Stock',
                  color: stockColor,
                  icon: Icons.warning_amber_rounded,
                ),
              if (onEdit != null)
                IconButton(
                  tooltip: 'Edit supply',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_outlined, size: 19),
                ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete supply',
                  onPressed: onDelete,
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    size: 19,
                    color: colors.error,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: item.stockRatio,
              minHeight: 8,
              backgroundColor: colors.primaryContainer.withValues(alpha: 0.5),
              color: stockColor,
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Row(
            children: [
              Expanded(
                child: Text(
                  '${item.quantity} ${item.unit}  (min ${item.minThreshold})',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              IconButton.outlined(
                tooltip: 'Dispatch 10',
                onPressed: item.quantity > 0 ? () => onAdjust(-10) : null,
                icon: const Icon(Icons.remove_rounded, size: 18),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              IconButton.filledTonal(
                tooltip: 'Restock 10',
                onPressed: () => onAdjust(10),
                icon: const Icon(Icons.add_rounded, size: 18),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
