import 'package:material_ui/material_ui.dart';

import '../constants/domain_enums.dart';
import '../models/community_listing.dart';
import '../models/distribution_hub.dart';
import '../models/relief_request.dart';
import '../models/supply_item.dart';
import '../services/supply_repository.dart';

/// Checklist entry tracked in the SupplyShare preparedness checklist.
class ChecklistItem {
  const ChecklistItem({
    required this.id,
    required this.title,
    required this.category,
    required this.checked,
    this.isPriority = false,
  });

  final String id;
  final String title;
  final String category;
  final bool checked;
  final bool isPriority;

  ChecklistItem copyWith({bool? checked}) => ChecklistItem(
        id: id,
        title: title,
        category: category,
        checked: checked ?? this.checked,
        isPriority: isPriority,
      );
}

/// Central reactive state controller for SupplyShare.
class SupplyShareProvider extends ChangeNotifier {
  SupplyShareProvider(this._repository) {
    _supplies = _repository.loadSupplies();
    _requests = _repository.loadRequests();
    _hubs = _repository.loadHubs();
    _communityListings = _repository.loadCommunityListings();
  }

  final SupplyRepository _repository;

  List<SupplyItem> _supplies = [];
  List<ReliefRequest> _requests = [];
  List<DistributionHub> _hubs = [];
  List<CommunityListing> _communityListings = [];
  ListingAvailability? _selectedAvailability;
  List<ChecklistItem> _checklist = [
    const ChecklistItem(
      id: 'chk-1',
      title: 'Water Purification & 20L Jerrycans',
      category: 'Hydration',
      checked: true,
    ),
    const ChecklistItem(
      id: 'chk-2',
      title: 'First-Aid Trauma Kit & Prescription Pack',
      category: 'Medical',
      checked: true,
    ),
    const ChecklistItem(
      id: 'chk-3',
      title: 'Hand-Crank / Solar Emergency Radio',
      category: 'Comms',
      checked: false,
    ),
    const ChecklistItem(
      id: 'chk-4',
      title: 'Thermal Blankets & Waterproof Tarp',
      category: 'Shelter',
      checked: true,
    ),
    const ChecklistItem(
      id: 'chk-5',
      title: 'High-Energy Rations (3-Day Supply)',
      category: 'Food',
      checked: false,
    ),
  ];

  SupplyCategory? _selectedCategory;
  UrgencyLevel? _selectedUrgency;
  String _searchQuery = '';

  List<SupplyItem> get supplies => List.unmodifiable(_supplies);
  List<ReliefRequest> get requests => List.unmodifiable(_requests);
  List<DistributionHub> get hubs => List.unmodifiable(_hubs);
  List<CommunityListing> get communityListings =>
      List.unmodifiable(_communityListings);
  ListingAvailability? get selectedAvailability => _selectedAvailability;

  List<CommunityListing> get filteredCommunityListings {
    if (_selectedAvailability == null) return communityListings;
    return _communityListings
        .where((l) => l.availability == _selectedAvailability)
        .toList();
  }

  void setAvailabilityFilter(ListingAvailability? availability) {
    _selectedAvailability = availability;
    notifyListeners();
  }

  Future<void> addCommunityListing({
    required String resourceName,
    required int quantity,
    required String unit,
    required String description,
    required ListingAvailability availability,
    required String donorName,
    required String location,
  }) async {
    final listing = CommunityListing(
      id: 'com-${DateTime.now().millisecondsSinceEpoch}',
      resourceName: resourceName.trim(),
      quantity: quantity.clamp(1, 999999),
      unit: unit.trim().isEmpty ? 'units' : unit.trim(),
      description: description.trim(),
      availability: availability,
      donorName: donorName.trim().isEmpty ? 'Community Member' : donorName.trim(),
      location: location.trim().isEmpty ? 'Local Pickup' : location.trim(),
      createdAt: DateTime.now(),
    );
    _communityListings = [listing, ..._communityListings];
    notifyListeners();
    await _repository.saveCommunityListings(_communityListings);
  }

  Future<void> cycleListingAvailability(String id) async {
    final index = _communityListings.indexWhere((l) => l.id == id);
    if (index == -1) return;
    final current = _communityListings[index];
    _communityListings[index] = current.copyWith(
      availability: current.availability.next,
    );
    notifyListeners();
    await _repository.saveCommunityListings(_communityListings);
  }
  List<ChecklistItem> get checklist => List.unmodifiable(_checklist);

  void toggleChecklistItem(String id) {
    final index = _checklist.indexWhere((e) => e.id == id);
    if (index == -1) return;
    _checklist[index] = _checklist[index].copyWith(
      checked: !_checklist[index].checked,
    );
    notifyListeners();
  }

  /// Adds missing preparedness actions from an assessment without duplicating titles.
  int generateFollowUpChecklist(List<ChecklistItem> followUps) {
    var added = 0;
    final existingTitles =
        _checklist.map((e) => e.title.toLowerCase()).toSet();
    final newItems = <ChecklistItem>[];
    for (final item in followUps) {
      if (!existingTitles.contains(item.title.toLowerCase())) {
        newItems.add(item);
        existingTitles.add(item.title.toLowerCase());
        added++;
      }
    }
    if (newItems.isNotEmpty) {
      _checklist = [...newItems, ..._checklist];
      notifyListeners();
    }
    return added;
  }

  SupplyCategory? get selectedCategory => _selectedCategory;
  UrgencyLevel? get selectedUrgency => _selectedUrgency;
  String get searchQuery => _searchQuery;

  int get totalStockUnits =>
      _supplies.fold<int>(0, (sum, item) => sum + item.quantity);

  int get lowStockCount =>
      _supplies.where((item) => item.isLowStock).length;

  int get activeRequestsCount => _requests
      .where((req) => req.status != RequestStatus.delivered)
      .length;

  int get criticalRequestsCount => _requests
      .where(
        (req) =>
            req.urgency == UrgencyLevel.critical &&
            req.status != RequestStatus.delivered,
      )
      .length;

  /// Percentage (0.0 - 1.0) representing overall hub stock & dispatch readiness.
  double get preparednessScore {
    if (_supplies.isEmpty) return 0;
    final healthyCount = _supplies.where((item) => !item.isLowStock).length;
    final stockHealth = healthyCount / _supplies.length;
    final deliveredCount =
        _requests.where((req) => req.status == RequestStatus.delivered).length;
    final requestHealth =
        _requests.isEmpty ? 1.0 : deliveredCount / _requests.length;
    return ((stockHealth * 0.7) + (requestHealth * 0.3)).clamp(0.0, 1.0);
  }

  /// Number of supply items that are currently well-stocked above minimum threshold.
  int get healthyStockCount =>
      _supplies.where((item) => !item.isLowStock).length;

  List<SupplyItem> get filteredSupplies {
    return _supplies.where((item) {
      final matchesCategory =
          _selectedCategory == null || item.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery = q.isEmpty ||
          item.name.toLowerCase().contains(q) ||
          item.hubName.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<ReliefRequest> get filteredRequests {
    return _requests.where((req) {
      return _selectedUrgency == null || req.urgency == _selectedUrgency;
    }).toList();
  }

  void setCategoryFilter(SupplyCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setUrgencyFilter(UrgencyLevel? urgency) {
    _selectedUrgency = urgency;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> adjustSupplyQuantity(String id, int delta) async {
    final index = _supplies.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final current = _supplies[index];
    final nextQty = (current.quantity + delta).clamp(0, 999999);
    _supplies[index] = current.copyWith(
      quantity: nextQty,
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _repository.saveSupplies(_supplies);
  }

  Future<void> addSupplyItem({
    required String name,
    required SupplyCategory category,
    required int quantity,
    required String unit,
    required int minThreshold,
    required String hubName,
  }) async {
    final item = SupplyItem(
      id: 'sup-${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      category: category,
      quantity: quantity,
      unit: unit.trim().isEmpty ? 'units' : unit.trim(),
      minThreshold: minThreshold,
      hubName: hubName.trim().isEmpty ? 'Central Civic Hub' : hubName.trim(),
      updatedAt: DateTime.now(),
    );
    _supplies = [item, ..._supplies];
    notifyListeners();
    await _repository.saveSupplies(_supplies);
  }

  Future<void> updateSupplyItem({
    required String id,
    required String name,
    required SupplyCategory category,
    required int quantity,
    required String unit,
    required int minThreshold,
    required String hubName,
  }) async {
    final index = _supplies.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _supplies[index] = _supplies[index].copyWith(
      name: name.trim(),
      category: category,
      quantity: quantity.clamp(0, 999999),
      unit: unit.trim().isEmpty ? 'units' : unit.trim(),
      minThreshold: minThreshold.clamp(0, 999999),
      hubName: hubName.trim().isEmpty ? 'Central Civic Hub' : hubName.trim(),
      updatedAt: DateTime.now(),
    );
    notifyListeners();
    await _repository.saveSupplies(_supplies);
  }

  Future<void> deleteSupplyItem(String id) async {
    _supplies = _supplies.where((item) => item.id != id).toList();
    notifyListeners();
    await _repository.saveSupplies(_supplies);
  }

  Future<void> advanceRequestStatus(String id) async {
    final index = _requests.indexWhere((req) => req.id == id);
    if (index == -1) return;
    final current = _requests[index];
    if (current.status == RequestStatus.delivered) return;
    _requests[index] = current.copyWith(status: current.status.next);
    notifyListeners();
    await _repository.saveRequests(_requests);
  }

  Future<void> createReliefRequest({
    required String title,
    required String location,
    required SupplyCategory category,
    required int quantityNeeded,
    required String unit,
    required UrgencyLevel urgency,
    required String requesterName,
    String notes = '',
  }) async {
    final request = ReliefRequest(
      id: 'req-${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      location: location.trim(),
      category: category,
      quantityNeeded: quantityNeeded,
      unit: unit.trim().isEmpty ? 'units' : unit.trim(),
      urgency: urgency,
      status: RequestStatus.pending,
      requesterName: requesterName.trim().isEmpty ? 'Field Team' : requesterName.trim(),
      createdAt: DateTime.now(),
      notes: notes.trim(),
    );
    _requests = [request, ..._requests];
    notifyListeners();
    await _repository.saveRequests(_requests);
  }
}

/// InheritedNotifier scope exposing [SupplyShareProvider] down the widget tree.
class SupplyShareScope extends InheritedNotifier<SupplyShareProvider> {
  const SupplyShareScope({
    super.key,
    required SupplyShareProvider provider,
    required super.child,
  }) : super(notifier: provider);

  static SupplyShareProvider of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SupplyShareScope>();
    assert(scope != null, 'No SupplyShareScope found in widget tree');
    return scope!.notifier!;
  }
}
