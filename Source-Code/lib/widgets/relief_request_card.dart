import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../constants/domain_enums.dart';
import '../models/relief_request.dart';
import '../utils/formatters.dart';
import 'status_badge.dart';
import 'supply_card.dart';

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

    return SupplyCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              StatusBadge(
                label: request.urgency.label,
                color: urgencyColor,
                icon: Icons.priority_high_rounded,
              ),
              const SizedBox(width: AppConstants.spaceSm),
              StatusBadge(label: request.status.label, color: statusColor),
              const Spacer(),
              Text(
                SupplyFormatters.relativeTime(request.createdAt),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Text(
            request.title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: colors.secondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  request.location,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
          ),
          if (request.notes.isNotEmpty) ...[
            const SizedBox(height: AppConstants.spaceSm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: colors.primaryContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: Text(
                request.notes,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
          const SizedBox(height: AppConstants.spaceMd),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Need: ${request.quantityNeeded} ${request.unit} • ${request.requesterName}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              if (request.status != RequestStatus.delivered)
                FilledButton.icon(
                  onPressed: onAdvanceStatus,
                  icon: Icon(
                    request.status == RequestStatus.pending
                        ? Icons.local_shipping_outlined
                        : Icons.check_circle_outline_rounded,
                    size: 18,
                  ),
                  label: Text(
                    request.status == RequestStatus.pending
                        ? 'Dispatch'
                        : 'Delivered',
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
