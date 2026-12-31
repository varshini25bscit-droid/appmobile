import 'package:material_ui/material_ui.dart';

import '../models/supply_item.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';

/// Displays an inventory supply item with stock progress and quick +/- controls.
class SupplyItemCard extends StatelessWidget {
  const SupplyItemCard({
    super.key,
    required this.item,
    required this.onAdjust,
  });

  final SupplyItem item;
  final ValueChanged<int> onAdjust;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final stockColor = item.isOutOfStock
        ? colors.error
        : item.isLowStock
            ? const Color(0xFFD97706)
            : const Color(0xFF15803D);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(SupplyFormatters.categoryIcon(item.category), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.name,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        '${item.hubName} • ${item.category.label}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                if (item.isLowStock)
                  StatusBadge(
                    label: item.isOutOfStock ? 'Out' : 'Low Stock',
                    color: stockColor,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: item.stockRatio,
                minHeight: 7,
                backgroundColor: colors.surfaceContainerHighest,
                color: stockColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${item.quantity} ${item.unit}  (min ${item.minThreshold})',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                IconButton.outlined(
                  tooltip: 'Dispatch 10',
                  onPressed: item.quantity > 0 ? () => onAdjust(-10) : null,
                  icon: const Icon(Icons.remove, size: 18),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Restock 10',
                  onPressed: () => onAdjust(10),
                  icon: const Icon(Icons.add, size: 18),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
