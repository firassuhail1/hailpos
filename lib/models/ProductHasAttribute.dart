import 'package:pos/models/ProductAttribute.dart';

class ProductHasAttribute {
  final int? id;
  final int productId;
  final int productAttributeId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  // Relasi (optional)
  final ProductAttribute? attribute;

  ProductHasAttribute({
    this.id,
    required this.productId,
    required this.productAttributeId,
    this.createdAt,
    this.updatedAt,
    this.attribute,
  });

  factory ProductHasAttribute.fromJson(Map<String, dynamic> json) {
    return ProductHasAttribute(
      id: json['id'] as int?,
      productId: json['product_id'] as int,
      productAttributeId: json['product_attribute_id'] as int,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : null,
      attribute: json['attribute'] != null
          ? ProductAttribute.fromJson(json['attribute'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'product_attribute_id': productAttributeId,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      if (attribute != null) 'attribute': attribute!.toJson(),
    };
  }
}
