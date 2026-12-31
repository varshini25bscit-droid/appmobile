import 'package:material_ui/material_ui.dart';

import '../constants/domain_enums.dart';

/// Presentation and formatting utilities for SupplyShare.
abstract final class SupplyFormatters {
  static String relativeTime(DateTime timestamp) {
    final diff = DateTime.now().difference(timestamp);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static IconData categoryIcon(SupplyCategory category) => switch (category) {
        SupplyCategory.water => Icons.water_drop_outlined,
        SupplyCategory.food => Icons.inventory_2_outlined,
        SupplyCategory.medical => Icons.medical_services_outlined,
        SupplyCategory.power => Icons.flashlight_on_outlined,
        SupplyCategory.hygiene => Icons.clean_hands_outlined,
        SupplyCategory.shelter => Icons.night_shelter_outlined,
      };

  static Color urgencyColor(UrgencyLevel urgency, ColorScheme scheme) => switch (urgency) {
        UrgencyLevel.critical => scheme.error,
        UrgencyLevel.high => const Color(0xFFD97706),
        UrgencyLevel.medium => scheme.primary,
        UrgencyLevel.low => scheme.secondary,
      };

  static Color statusColor(RequestStatus status, ColorScheme scheme) => switch (status) {
        RequestStatus.pending => const Color(0xFFD97706),
        RequestStatus.dispatched => scheme.primary,
        RequestStatus.delivered => const Color(0xFF15803D),
      };

  static Color hubStatusColor(HubStatus status, ColorScheme scheme) => switch (status) {
        HubStatus.operational => const Color(0xFF15803D),
        HubStatus.strained => const Color(0xFFD97706),
        HubStatus.offline => scheme.error,
      };
}
