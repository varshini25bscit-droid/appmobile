import '../constants/domain_enums.dart';
import '../models/community_listing.dart';
import '../models/distribution_hub.dart';
import '../models/relief_request.dart';
import '../models/supply_item.dart';

/// Immutable field-protocol entry displayed in the Hubs & Protocols view.
class FieldProtocol {
  const FieldProtocol({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;
}

/// Default offline-first seed datasets for SupplyShare.
abstract final class DisasterSeedData {
  static List<SupplyItem> supplies() {
    final now = DateTime.now();
    return [
      SupplyItem(
        id: 'sup-01',
        name: 'Drinking Water (20L Jerrycans)',
        category: SupplyCategory.water,
        quantity: 340,
        unit: 'cans',
        minThreshold: 120,
        hubName: 'Central Civic Hub',
        updatedAt: now.subtract(const Duration(minutes: 18)),
      ),
      SupplyItem(
        id: 'sup-02',
        name: 'Emergency Food Rations',
        category: SupplyCategory.food,
        quantity: 820,
        unit: 'packs',
        minThreshold: 300,
        hubName: 'Central Civic Hub',
        updatedAt: now.subtract(const Duration(minutes: 32)),
      ),
      SupplyItem(
        id: 'sup-03',
        name: 'First Aid Kit & Trauma Pack',
        category: SupplyCategory.medical,
        quantity: 42,
        unit: 'kits',
        minThreshold: 60,
        hubName: 'North District Depot',
        updatedAt: now.subtract(const Duration(minutes: 45)),
      ),
      SupplyItem(
        id: 'sup-04',
        name: 'LED Emergency Flashlights',
        category: SupplyCategory.power,
        quantity: 110,
        unit: 'units',
        minThreshold: 50,
        hubName: 'North District Depot',
        updatedAt: now.subtract(const Duration(hours: 1)),
      ),
      SupplyItem(
        id: 'sup-05',
        name: 'Alkaline & Lithium Batteries',
        category: SupplyCategory.power,
        quantity: 260,
        unit: 'packs',
        minThreshold: 100,
        hubName: 'Central Civic Hub',
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      SupplyItem(
        id: 'sup-06',
        name: 'Hygiene Products & Sanitation Kits',
        category: SupplyCategory.hygiene,
        quantity: 75,
        unit: 'kits',
        minThreshold: 90,
        hubName: 'Harbor Staging Point',
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      SupplyItem(
        id: 'sup-07',
        name: 'Essential Supplies (Blankets & Tarps)',
        category: SupplyCategory.shelter,
        quantity: 95,
        unit: 'sets',
        minThreshold: 100,
        hubName: 'Harbor Staging Point',
        updatedAt: now.subtract(const Duration(hours: 4)),
      ),
    ];
  }

  static List<ReliefRequest> requests() {
    final now = DateTime.now();
    return [
      ReliefRequest(
        id: 'req-101',
        title: 'Clean Drinking Water & Purification Tablets',
        location: 'Riverbank Shelter B • Sector 4',
        category: SupplyCategory.water,
        quantityNeeded: 120,
        unit: 'cans',
        urgency: UrgencyLevel.critical,
        status: RequestStatus.pending,
        requesterName: 'Dr. A. Mehta (Field Lead)',
        createdAt: now.subtract(const Duration(minutes: 14)),
        notes: 'Pipeline pressure lost; 280 evacuees currently on site.',
      ),
      ReliefRequest(
        id: 'req-102',
        title: 'Trauma Dressing & Insulin Cold Packs',
        location: 'East Ward Mobile Clinic',
        category: SupplyCategory.medical,
        quantityNeeded: 25,
        unit: 'kits',
        urgency: UrgencyLevel.high,
        status: RequestStatus.dispatched,
        requesterName: 'Nurse R. Sharma',
        createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
        notes: 'Courier van #4 en route via Highway 9.',
      ),
      ReliefRequest(
        id: 'req-103',
        title: 'Family Dry Ration & Baby Formula Boxes',
        location: 'Hillcrest School Relief Camp',
        category: SupplyCategory.food,
        quantityNeeded: 150,
        unit: 'packs',
        urgency: UrgencyLevel.medium,
        status: RequestStatus.delivered,
        requesterName: 'K. Patel (Camp Coordinator)',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
    ];
  }

  static List<DistributionHub> hubs() {
    final now = DateTime.now();
    return [
      DistributionHub(
        id: 'hub-01',
        name: 'Central Civic Hub',
        district: 'Metro Zone A',
        capacityPercent: 78,
        activeVolunteers: 34,
        status: HubStatus.operational,
        lastSyncedAt: now.subtract(const Duration(minutes: 6)),
      ),
      DistributionHub(
        id: 'hub-02',
        name: 'North District Depot',
        district: 'Sector 7',
        capacityPercent: 91,
        activeVolunteers: 19,
        status: HubStatus.strained,
        lastSyncedAt: now.subtract(const Duration(minutes: 22)),
      ),
      DistributionHub(
        id: 'hub-03',
        name: 'Harbor Staging Point',
        district: 'Coastal Ward',
        capacityPercent: 45,
        activeVolunteers: 12,
        status: HubStatus.operational,
        lastSyncedAt: now.subtract(const Duration(hours: 1)),
      ),
    ];
  }

  static const List<FieldProtocol> protocols = [
    FieldProtocol(
      title: '1. Prioritize Potable Water & Medical Triage',
      subtitle: 'Allocate minimum 3L/person/day before non-essential cargo.',
    ),
    FieldProtocol(
      title: '2. Verify Hub Stock Before Dispatch',
      subtitle: 'Deduct units immediately on dispatch to prevent double-booking.',
    ),
    FieldProtocol(
      title: '3. Offline-First Field Logging',
      subtitle: 'All updates persist locally on-device when cellular networks drop.',
    ),
  ];

  static List<CommunityListing> communityListings() {
    final now = DateTime.now();
    return [
      CommunityListing(
        id: 'com-01',
        resourceName: 'Sealed Bottled Water Cases (24pk)',
        quantity: 18,
        unit: 'cases',
        description:
            'Unopened 500ml water cases ready for pickup or shelter delivery.',
        availability: ListingAvailability.available,
        donorName: 'Oakwood Community Center',
        location: 'Sector 2 • West Gate',
        createdAt: now.subtract(const Duration(minutes: 25)),
      ),
      CommunityListing(
        id: 'com-02',
        resourceName: 'Portable Solar Power Stations',
        quantity: 4,
        unit: 'units',
        description:
            'Fully charged 300W solar generators for medical & phone charging.',
        availability: ListingAvailability.limited,
        donorName: 'M. Vance (Volunteer)',
        location: 'Maple Street Staging',
        createdAt: now.subtract(const Duration(hours: 1, minutes: 10)),
      ),
      CommunityListing(
        id: 'com-03',
        resourceName: 'Family Hygiene & Baby Care Packs',
        quantity: 30,
        unit: 'packs',
        description:
            'Includes soap, sanitizer, sanitary pads, diapers, and wet wipes.',
        availability: ListingAvailability.available,
        donorName: 'Civic Relief Guild',
        location: 'Downtown Hall • Bay 3',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    ];
  }
}
