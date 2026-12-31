import 'dart:convert';

import '../constants/app_constants.dart';
import '../data/disaster_seed_data.dart';
import '../models/community_listing.dart';
import '../models/distribution_hub.dart';
import '../models/relief_request.dart';
import '../models/supply_item.dart';
import 'local_storage_service.dart';

/// Repository managing offline-first disaster relief inventory, requests, and hubs.
class SupplyRepository {
  SupplyRepository(this._storage);

  final LocalStorageService _storage;

  List<SupplyItem> loadSupplies() {
    return _loadList(
      AppConstants.storageSuppliesKey,
      SupplyItem.fromJson,
      DisasterSeedData.supplies,
    );
  }

  Future<void> saveSupplies(List<SupplyItem> items) async {
    await _saveList(AppConstants.storageSuppliesKey, items, (e) => e.toJson());
  }

  List<ReliefRequest> loadRequests() {
    return _loadList(
      AppConstants.storageRequestsKey,
      ReliefRequest.fromJson,
      DisasterSeedData.requests,
    );
  }

  Future<void> saveRequests(List<ReliefRequest> requests) async {
    await _saveList(AppConstants.storageRequestsKey, requests, (e) => e.toJson());
  }

  List<DistributionHub> loadHubs() {
    return _loadList(
      AppConstants.storageHubsKey,
      DistributionHub.fromJson,
      DisasterSeedData.hubs,
    );
  }

  Future<void> saveHubs(List<DistributionHub> hubs) async {
    await _saveList(AppConstants.storageHubsKey, hubs, (e) => e.toJson());
  }

  List<CommunityListing> loadCommunityListings() {
    return _loadList(
      AppConstants.storageCommunityListingsKey,
      CommunityListing.fromJson,
      DisasterSeedData.communityListings,
    );
  }

  Future<void> saveCommunityListings(List<CommunityListing> listings) async {
    await _saveList(
      AppConstants.storageCommunityListingsKey,
      listings,
      (e) => e.toJson(),
    );
  }

  List<T> _loadList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
    List<T> Function() fallback,
  ) {
    final raw = _storage.getString(key);
    if (raw == null || raw.isEmpty) {
      return fallback();
    }
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return fallback();
    }
  }

  Future<void> _saveList<T>(
    String key,
    List<T> items,
    Map<String, dynamic> Function(T) toJson,
  ) async {
    final encoded = jsonEncode(items.map(toJson).toList());
    await _storage.setString(key, encoded);
  }
}
