import 'dart:convert';

import '../core/app_constants.dart';
import '../core/domain_enums.dart';
import '../models/distribution_hub.dart';
import '../models/relief_request.dart';
import '../models/supply_item.dart';
import 'local_storage_service.dart';

/// Repository managing offline-first disaster relief inventory, requests, and hubs.
class SupplyRepository {
  SupplyRepository(this._storage);

  final LocalStorageService _storage;

  List<SupplyItem> loadSupplies() {
    final raw = _storage.getString(AppConstants.storageSuppliesKey);
    if (raw == null || raw.isEmpty) {
      return _seedSupplies();
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => SupplyItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _seedSupplies();
    }
  }

  Future<void> saveSupplies(List<SupplyItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _storage.setString(AppConstants.storageSuppliesKey, encoded);
  }

  List<ReliefRequest> loadRequests() {
    final raw = _storage.getString(AppConstants.storageRequestsKey);
    if (raw == null || raw.isEmpty) {
      return _seedRequests();
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => ReliefRequest.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _seedRequests();
    }
  }

  Future<void> saveRequests(List<ReliefRequest> requests) async {
    final encoded = jsonEncode(requests.map((e) => e.toJson()).toList());
    await _storage.setString(AppConstants.storageRequestsKey, encoded);
  }

  List<DistributionHub> loadHubs() {
    final raw = _storage.getString(AppConstants.storageHubsKey);
    if (raw == null || raw.isEmpty) {
      return _seedHubs();
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => DistributionHub.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return _seedHubs();
    }
  }

  Future<void> saveHubs(List<DistributionHub> hubs) async {
    final encoded = jsonEncode(hubs.map((e) => e.toJson()).toList());
    await _storage.setString(AppConstants.storageHubsKey, encoded);
  }

  List<SupplyItem> _seedSupplies() {
    final now = DateTime.now();
    return [
      SupplyItem(
        id: 'sup-01',
        name: 'Potable Water Jerrycans (20L)',
        category: SupplyCategory.water,
        quantity: 340,
        unit: 'cans',
        minThreshold: 120,
        hubName: 'Central Civic Hub',
        updatedAt: now.subtract(const Duration(minutes: 18)),
      ),
      SupplyItem(
        id: 'sup-02',
        name: 'Trauma & First-Aid Field Kits',
        category: SupplyCategory.medical,
        quantity: 42,
        unit: 'kits',
        minThreshold: 60,
        hubName: 'North District Depot',
        updatedAt: now.subtract(const Duration(minutes: 45)),
      ),
      SupplyItem(
        id: 'sup-03',
        name: 'High-Energy Emergency Rations',
        category: SupplyCategory.food,
        quantity: 820,
        unit: 'packs',
        minThreshold: 300,
        hubName: 'Central Civic Hub',
        updatedAt: now.subtract(const Duration(hours: 2)),
      ),
      SupplyItem(
        id: 'sup-04',
        name: 'Thermal Relief Blankets',
        category: SupplyCategory.shelter,
        quantity: 95,
        unit: 'units',
        minThreshold: 100,
        hubName: 'Harbor Staging Point',
        updatedAt: now.subtract(const Duration(hours: 3)),
      ),
      SupplyItem(
        id: 'sup-05',
        name: 'Solar Lantern & Radio Packs',
        category: SupplyCategory.power,
        quantity: 64,
        unit: 'sets',
        minThreshold: 40,
        hubName: 'North District Depot',
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
    ];
  }

  List<ReliefRequest> _seedRequests() {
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

  List<DistributionHub> _seedHubs() {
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
}
