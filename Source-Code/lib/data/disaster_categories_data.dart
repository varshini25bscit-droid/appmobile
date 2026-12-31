import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import '../models/disaster_category.dart';

/// Curated disaster categories and preparedness protocols for SupplyShare.
abstract final class DisasterCategoriesData {
  static const List<DisasterCategoryItem> categories = [
    DisasterCategoryItem(
      id: 'floods',
      name: 'Floods',
      description: 'Flash floods, river overflow & waterlogged zones',
      icon: Icons.water_rounded,
      accentColor: AppConstants.skyBlue,
      preparednessSummary:
          'Prioritize clean drinking water, elevated storage, and waterproof emergency kits.',
      preparednessSteps: [
        'Store at least 3L of potable water per person per day for 72 hours.',
        'Move critical supplies, electronics, and documents to higher ground.',
        'Avoid walking or driving through moving floodwater; monitor local alerts.',
      ],
    ),
    DisasterCategoryItem(
      id: 'cyclones',
      name: 'Cyclones',
      description: 'High winds, coastal surges & prolonged outages',
      icon: Icons.cyclone_rounded,
      accentColor: AppConstants.navyMuted,
      preparednessSummary:
          'Secure shelter structures, backup power, and multi-day dry rations before landfall.',
      preparednessSteps: [
        'Charge power banks, solar lanterns, and battery-powered emergency radios.',
        'Reinforce windows/doors and stage tarps, ropes, and thermal blankets.',
        'Identify the nearest inland evacuation shelter and staging hub.',
      ],
    ),
    DisasterCategoryItem(
      id: 'earthquakes',
      name: 'Earthquakes',
      description: 'Seismic tremors, structural damage & aftershocks',
      icon: Icons.sensors_rounded,
      accentColor: AppConstants.statusWarning,
      preparednessSummary:
          'Keep trauma kits, whistles, and sturdy footwear accessible for rapid evacuation.',
      preparednessSteps: [
        'Drop, Cover, and Hold On during shaking; stay clear of glass and heavy shelves.',
        'Keep trauma dressings, dust masks, and a flashlight near exits.',
        'Inspect gas/water lines after tremors and prepare for aftershocks.',
      ],
    ),
    DisasterCategoryItem(
      id: 'fire',
      name: 'Fire',
      description: 'Wildfires, urban blazes & smoke-affected areas',
      icon: Icons.local_fire_department_rounded,
      accentColor: AppConstants.statusDanger,
      preparednessSummary:
          'Maintain N95 respirators, burn-care supplies, and clear two-way evacuation routes.',
      preparednessSteps: [
        'Keep N95/P100 masks and eye protection ready for heavy smoke.',
        'Clear dry brush around shelters and verify fire extinguisher pressure.',
        'Evacuate immediately when authorities issue a mandatory order.',
      ],
    ),
    DisasterCategoryItem(
      id: 'storms',
      name: 'Storms',
      description: 'Severe thunderstorms, hail & grid disruptions',
      icon: Icons.thunderstorm_rounded,
      accentColor: AppConstants.skyBlue,
      preparednessSummary:
          'Prepare surge protection, emergency lighting, and rapid shelter-in-place kits.',
      preparednessSteps: [
        'Unplug sensitive medical/comms equipment before lightning peaks.',
        'Stage backup batteries, warm clothing, and non-perishable rations.',
        'Stay indoors away from windows until storm advisories clear.',
      ],
    ),
    DisasterCategoryItem(
      id: 'other',
      name: 'Other Emergencies',
      description: 'Heatwaves, landslides, hazmat & utility failures',
      icon: Icons.emergency_rounded,
      accentColor: AppConstants.statusSuccess,
      preparednessSummary:
          'Maintain an all-hazards go-bag and offline contact directory for rapid coordination.',
      preparednessSteps: [
        'Keep an all-hazards kit with water, first aid, cash, and ID copies.',
        'Coordinate with local SupplyShare hubs for specialized relief requests.',
        'Check on vulnerable neighbors, elderly residents, and clinics.',
      ],
    ),
  ];
}
