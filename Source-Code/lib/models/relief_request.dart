import '../constants/domain_enums.dart';

/// Represents an emergency supply request from a field team or shelter.
class ReliefRequest {
  const ReliefRequest({
    required this.id,
    required this.title,
    required this.location,
    required this.category,
    required this.quantityNeeded,
    required this.unit,
    required this.urgency,
    required this.status,
    required this.requesterName,
    required this.createdAt,
    this.notes = '',
  });

  final String id;
  final String title;
  final String location;
  final SupplyCategory category;
  final int quantityNeeded;
  final String unit;
  final UrgencyLevel urgency;
  final RequestStatus status;
  final String requesterName;
  final DateTime createdAt;
  final String notes;

  ReliefRequest copyWith({
    String? id,
    String? title,
    String? location,
    SupplyCategory? category,
    int? quantityNeeded,
    String? unit,
    UrgencyLevel? urgency,
    RequestStatus? status,
    String? requesterName,
    DateTime? createdAt,
    String? notes,
  }) {
    return ReliefRequest(
      id: id ?? this.id,
      title: title ?? this.title,
      location: location ?? this.location,
      category: category ?? this.category,
      quantityNeeded: quantityNeeded ?? this.quantityNeeded,
      unit: unit ?? this.unit,
      urgency: urgency ?? this.urgency,
      status: status ?? this.status,
      requesterName: requesterName ?? this.requesterName,
      createdAt: createdAt ?? this.createdAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'location': location,
        'category': category.name,
        'quantityNeeded': quantityNeeded,
        'unit': unit,
        'urgency': urgency.name,
        'status': status.name,
        'requesterName': requesterName,
        'createdAt': createdAt.toIso8601String(),
        'notes': notes,
      };

  factory ReliefRequest.fromJson(Map<String, dynamic> json) => ReliefRequest(
        id: json['id'] as String,
        title: json['title'] as String,
        location: json['location'] as String,
        category: SupplyCategory.fromName(json['category'] as String),
        quantityNeeded: (json['quantityNeeded'] as num).toInt(),
        unit: json['unit'] as String,
        urgency: UrgencyLevel.fromName(json['urgency'] as String),
        status: RequestStatus.fromName(json['status'] as String),
        requesterName: json['requesterName'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        notes: (json['notes'] as String?) ?? '',
      );
}
