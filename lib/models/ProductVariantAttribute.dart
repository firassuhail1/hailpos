import 'package:pos/models/ProductAttribute.dart';
import 'package:pos/models/ProductAttributeValue.dart';

class ProductVariantAttribute {
  final int? id;
  final int variantId;
  final int attributeId;
  final int attributeValueId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Relasi (optional, bisa di-populate dari API)
  final ProductAttribute? attribute;
  final ProductAttributeValue? attributeValue;

  ProductVariantAttribute({
    this.id,
    required this.variantId,
    required this.attributeId,
    required this.attributeValueId,
    this.createdAt,
    this.updatedAt,
    this.attribute,
    this.attributeValue,
  });

  factory ProductVariantAttribute.fromJson(Map<String, dynamic> json) {
    return ProductVariantAttribute(
      id: json['id'] as int?,
      variantId: json['variant_id'] as int,
      attributeId: json['attribute_id'] as int,
      attributeValueId: json['attribute_value_id'] as int,
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at'])
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at'])
              : null,
      attribute:
          json['attribute'] != null
              ? ProductAttribute.fromJson(
                json['attribute'] as Map<String, dynamic>,
              )
              : null,
      attributeValue:
          json['attribute_value'] != null
              ? ProductAttributeValue.fromJson(
                json['attribute_value'] as Map<String, dynamic>,
              )
              : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'variant_id': variantId,
      'attribute_id': attributeId,
      'attribute_value_id': attributeValueId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (attribute != null) 'attribute': attribute!.toJson(),
      if (attributeValue != null) 'attribute_value': attributeValue!.toJson(),
    };
  }

  ProductVariantAttribute copyWith({
    int? id,
    int? variantId,
    int? attributeId,
    int? attributeValueId,
    DateTime? createdAt,
    DateTime? updatedAt,
    ProductAttribute? attribute,
    ProductAttributeValue? attributeValue,
  }) {
    return ProductVariantAttribute(
      id: id ?? this.id,
      variantId: variantId ?? this.variantId,
      attributeId: attributeId ?? this.attributeId,
      attributeValueId: attributeValueId ?? this.attributeValueId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      attribute: attribute ?? this.attribute,
      attributeValue: attributeValue ?? this.attributeValue,
    );
  }
}
