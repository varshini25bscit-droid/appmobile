import 'package:material_ui/material_ui.dart';

import '../constants/domain_enums.dart';
import '../models/relief_request.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';

/// Displays an emergency relief request with urgency, status, and dispatch action.
class ReliefRequestCard extends StatelessWidget {
  const ReliefRequestCard({
    super.key,
    required this.request,
    required this.onAdvanceStatus,
  });

  final ReliefRequest request;
  final VoidCallback onAdvanceStatus;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final urgencyColor = SupplyFormatters.urgencyColor(request.urgency, colors);
    final statusColor = SupplyFormatters.statusColor(request.status, colors);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                StatusBadge(label: request.urgency.label, color: urgencyColor),
                const SizedBox(width: 8),
                StatusBadge(label: request.status.label, color: statusColor),
                const Spacer(),
                Text(
                  SupplyFormatters.relativeTime(request.createdAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              request.title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(Icons.location_on_outlined, size: 16, color: colors.onSurfaceVariant),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    request.location,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ),
              ],
            ),
            if (request.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                request.notes,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Need: ${request.quantityNeeded} ${request.unit} • ${request.requesterName}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ),
                if (request.status != RequestStatus.delivered)
                  FilledButton.tonal(
                    onPressed: onAdvanceStatus,
                    child: Text(
                      request.status == RequestStatus.pending
                          ? 'Dispatch'
                          : 'Mark Delivered',
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
