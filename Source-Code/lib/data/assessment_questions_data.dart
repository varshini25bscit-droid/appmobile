import 'package:material_ui/material_ui.dart';

/// Answer option for a structured preparedness assessment question.
class AssessmentOption {
  const AssessmentOption({
    required this.id,
    required this.label,
    required this.points,
  });

  final String id;
  final String label;
  final int points;
}

/// Structured question covering a core disaster preparedness domain.
class AssessmentQuestion {
  const AssessmentQuestion({
    required this.id,
    required this.domain,
    required this.prompt,
    required this.icon,
    required this.options,
  });

  final String id;
  final String domain;
  final String prompt;
  final IconData icon;
  final List<AssessmentOption> options;
}

/// Curated 7-domain disaster preparedness assessment questions.
abstract final class AssessmentQuestionsData {
  static const List<AssessmentQuestion> questions = [
    AssessmentQuestion(
      id: 'q_supplies',
      domain: 'Emergency Supplies',
      prompt: 'Do you have essential emergency gear (flashlights, blankets, tarps, tools) packed and accessible?',
      icon: Icons.backpack_outlined,
      options: [
        AssessmentOption(id: 'ready', label: 'Complete Kit', points: 2),
        AssessmentOption(id: 'partial', label: 'Partial Gear', points: 1),
        AssessmentOption(id: 'none', label: 'Not Ready', points: 0),
      ],
    ),
    AssessmentQuestion(
      id: 'q_water',
      domain: 'Drinking Water',
      prompt: 'How much safe drinking water (at least 3L per person/day) or purification capacity is stored?',
      icon: Icons.water_drop_outlined,
      options: [
        AssessmentOption(id: 'ready', label: '72+ Hours', points: 2),
        AssessmentOption(id: 'partial', label: '24–48 Hours', points: 1),
        AssessmentOption(id: 'none', label: 'Under 24h', points: 0),
      ],
    ),
    AssessmentQuestion(
      id: 'q_food',
      domain: 'Food Availability',
      prompt: 'Are non-perishable emergency rations and special dietary/infant foods stocked?',
      icon: Icons.inventory_2_outlined,
      options: [
        AssessmentOption(id: 'ready', label: '3+ Days Stock', points: 2),
        AssessmentOption(id: 'partial', label: '1–2 Days', points: 1),
        AssessmentOption(id: 'none', label: 'Unprepared', points: 0),
      ],
    ),
    AssessmentQuestion(
      id: 'q_first_aid',
      domain: 'First Aid',
      prompt: 'Is a stocked trauma/first-aid kit and a 7-day supply of essential medications ready?',
      icon: Icons.medical_services_outlined,
      options: [
        AssessmentOption(id: 'ready', label: 'Fully Stocked', points: 2),
        AssessmentOption(id: 'partial', label: 'Basic Only', points: 1),
        AssessmentOption(id: 'none', label: 'Missing', points: 0),
      ],
    ),
    AssessmentQuestion(
      id: 'q_comms',
      domain: 'Communication',
      prompt: 'Do you have backup power banks, a solar/battery radio, and offline alert access?',
      icon: Icons.cell_tower_rounded,
      options: [
        AssessmentOption(id: 'ready', label: 'Backup Ready', points: 2),
        AssessmentOption(id: 'partial', label: 'Phone Only', points: 1),
        AssessmentOption(id: 'none', label: 'No Backup', points: 0),
      ],
    ),
    AssessmentQuestion(
      id: 'q_evac',
      domain: 'Evacuation Readiness',
      prompt: 'Have evacuation routes, nearest SupplyShare hubs, and a grab-and-go plan been verified?',
      icon: Icons.directions_run_rounded,
      options: [
        AssessmentOption(id: 'ready', label: 'Plan Verified', points: 2),
        AssessmentOption(id: 'partial', label: 'In Progress', points: 1),
        AssessmentOption(id: 'none', label: 'No Plan', points: 0),
      ],
    ),
    AssessmentQuestion(
      id: 'q_contacts',
      domain: 'Emergency Contacts',
      prompt: 'Are emergency contacts, local shelters, and a family meeting point saved offline and printed?',
      icon: Icons.contact_phone_outlined,
      options: [
        AssessmentOption(id: 'ready', label: 'Saved & Printed', points: 2),
        AssessmentOption(id: 'partial', label: 'Phone Only', points: 1),
        AssessmentOption(id: 'none', label: 'Not Saved', points: 0),
      ],
    ),
  ];
}
