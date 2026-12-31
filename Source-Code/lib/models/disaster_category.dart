import 'package:material_ui/material_ui.dart';

/// Represents a disaster hazard category with preparedness guidance.
class DisasterCategoryItem {
  const DisasterCategoryItem({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.accentColor,
    required this.preparednessSummary,
    required this.preparednessSteps,
  });

  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color accentColor;
  final String preparednessSummary;
  final List<String> preparednessSteps;
}
