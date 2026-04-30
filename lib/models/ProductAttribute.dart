import 'package:pos/models/ProductAttributeValue.dart';

class ProductAttribute {
  final int id;
  final String name;
  final String displayName;
  final int sortOrder;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ProductAttributeValue> values;

  ProductAttribute({
    required this.id,
    required this.name,
    required this.displayName,
    this.sortOrder = 0,
    this.isActive = true,
    this.createdAt,
    this.updatedAt,
    this.values = const [],
  });

  factory ProductAttribute.fromJson(Map<String, dynamic> json) {
    return ProductAttribute(
      id: json['id'] as int,
      name: json['name'] as String,
      displayName: json['display_name'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
      values:
          (json['values'] as List?)
              ?.map(
                (v) =>
                    ProductAttributeValue.fromJson(v as Map<String, dynamic>),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'display_name': displayName,
      'sort_order': sortOrder,
      'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      'values': values.map((v) => v.toJson()).toList(),
    };
  }

  ProductAttribute copyWith({
    int? id,
    String? name,
    String? displayName,
    int? sortOrder,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ProductAttributeValue>? values,
  }) {
    return ProductAttribute(
      id: id ?? this.id,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      sortOrder: sortOrder ?? this.sortOrder,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      values: values ?? this.values,
    );
  }
}
