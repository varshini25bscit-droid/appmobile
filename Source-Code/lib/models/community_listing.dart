import '../constants/domain_enums.dart';

/// Represents a community-shared disaster relief resource listing.
class CommunityListing {
  const CommunityListing({
    required this.id,
    required this.resourceName,
    required this.quantity,
    required this.unit,
    required this.description,
    required this.availability,
    required this.donorName,
    required this.location,
    required this.createdAt,
  });

  final String id;
  final String resourceName;
  final int quantity;
  final String unit;
  final String description;
  final ListingAvailability availability;
  final String donorName;
  final String location;
  final DateTime createdAt;

  CommunityListing copyWith({
    String? id,
    String? resourceName,
    int? quantity,
    String? unit,
    String? description,
    ListingAvailability? availability,
    String? donorName,
    String? location,
    DateTime? createdAt,
  }) {
    return CommunityListing(
      id: id ?? this.id,
      resourceName: resourceName ?? this.resourceName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      description: description ?? this.description,
      availability: availability ?? this.availability,
      donorName: donorName ?? this.donorName,
      location: location ?? this.location,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'resourceName': resourceName,
        'quantity': quantity,
        'unit': unit,
        'description': description,
        'availability': availability.name,
        'donorName': donorName,
        'location': location,
        'createdAt': createdAt.toIso8601String(),
      };

  factory CommunityListing.fromJson(Map<String, dynamic> json) =>
      CommunityListing(
        id: json['id'] as String,
        resourceName: json['resourceName'] as String,
        quantity: (json['quantity'] as num).toInt(),
        unit: json['unit'] as String,
        description: json['description'] as String,
        availability:
            ListingAvailability.fromName(json['availability'] as String),
        donorName: json['donorName'] as String,
        location: json['location'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
      );
}
