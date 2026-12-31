import '../constants/domain_enums.dart';

/// Represents a regional disaster relief distribution hub or staging center.
class DistributionHub {
  const DistributionHub({
    required this.id,
    required this.name,
    required this.district,
    required this.capacityPercent,
    required this.activeVolunteers,
    required this.status,
    required this.lastSyncedAt,
  });

  final String id;
  final String name;
  final String district;
  final int capacityPercent;
  final int activeVolunteers;
  final HubStatus status;
  final DateTime lastSyncedAt;

  DistributionHub copyWith({
    String? id,
    String? name,
    String? district,
    int? capacityPercent,
    int? activeVolunteers,
    HubStatus? status,
    DateTime? lastSyncedAt,
  }) {
    return DistributionHub(
      id: id ?? this.id,
      name: name ?? this.name,
      district: district ?? this.district,
      capacityPercent: capacityPercent ?? this.capacityPercent,
      activeVolunteers: activeVolunteers ?? this.activeVolunteers,
      status: status ?? this.status,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'district': district,
        'capacityPercent': capacityPercent,
        'activeVolunteers': activeVolunteers,
        'status': status.name,
        'lastSyncedAt': lastSyncedAt.toIso8601String(),
      };

  factory DistributionHub.fromJson(Map<String, dynamic> json) => DistributionHub(
        id: json['id'] as String,
        name: json['name'] as String,
        district: json['district'] as String,
        capacityPercent: (json['capacityPercent'] as num).toInt(),
        activeVolunteers: (json['activeVolunteers'] as num).toInt(),
        status: HubStatus.fromName(json['status'] as String),
        lastSyncedAt: DateTime.parse(json['lastSyncedAt'] as String),
      );
}
