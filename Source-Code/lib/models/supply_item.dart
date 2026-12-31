import '../constants/domain_enums.dart';

/// Represents a tracked emergency relief supply item at a distribution hub.
class SupplyItem {
  const SupplyItem({
    required this.id,
    required this.name,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.minThreshold,
    required this.hubName,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final SupplyCategory category;
  final int quantity;
  final String unit;
  final int minThreshold;
  final String hubName;
  final DateTime updatedAt;

  bool get isLowStock => quantity <= minThreshold;
  bool get isOutOfStock => quantity <= 0;

  double get stockRatio {
    if (minThreshold <= 0) return 1.0;
    return (quantity / (minThreshold * 2)).clamp(0.0, 1.0);
  }

  SupplyItem copyWith({
    String? id,
    String? name,
    SupplyCategory? category,
    int? quantity,
    String? unit,
    int? minThreshold,
    String? hubName,
    DateTime? updatedAt,
  }) {
    return SupplyItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      minThreshold: minThreshold ?? this.minThreshold,
      hubName: hubName ?? this.hubName,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'category': category.name,
        'quantity': quantity,
        'unit': unit,
        'minThreshold': minThreshold,
        'hubName': hubName,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SupplyItem.fromJson(Map<String, dynamic> json) => SupplyItem(
        id: json['id'] as String,
        name: json['name'] as String,
        category: SupplyCategory.fromName(json['category'] as String),
        quantity: (json['quantity'] as num).toInt(),
        unit: json['unit'] as String,
        minThreshold: (json['minThreshold'] as num).toInt(),
        hubName: json['hubName'] as String,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
