class ProductPricingTier {
  final int? id;
  final int productId;
  final int? productVariantId;
  final int minQuantity;
  final double price;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ProductPricingTier({
    this.id,
    required this.productId,
    this.productVariantId,
    required this.minQuantity,
    required this.price,
    this.createdAt,
    this.updatedAt,
  });

  factory ProductPricingTier.fromJson(Map<String, dynamic> json) {
    try {
      return ProductPricingTier(
        id: json['id'],
        productId: json['product_id'] ?? 0,
        productVariantId: json['product_variant_id'],
        minQuantity: int.tryParse(json['min_quantity'].toString()) ?? 0,
        price: double.tryParse(json['price'].toString()) ?? 0.0,
        createdAt:
            json['created_at'] != null
                ? DateTime.parse(json['created_at'])
                : null,
        updatedAt:
            json['updated_at'] != null
                ? DateTime.parse(json['updated_at'])
                : null,
      );
    } catch (e, stackTrace) {
      print("Error parsing ProductPricingTier: $e");
      print("Stack trace: $stackTrace");
      throw e;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'product_id': productId,
      'product_variant_id': productVariantId,
      'min_quantity': minQuantity,
      'price': price,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  // Copy with
  ProductPricingTier copyWith({
    int? id,
    int? productId,
    int? productVariantId,
    int? minQuantity,
    double? price,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ProductPricingTier(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productVariantId: productVariantId ?? this.productVariantId,
      minQuantity: minQuantity ?? this.minQuantity,
      price: price ?? this.price,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper method untuk display
  String getDisplayText() {
    return 'Min $minQuantity pcs @ Rp ${price.toStringAsFixed(0)}';
  }

  // Calculate discount percentage from regular price
  double getDiscountPercentage(double regularPrice) {
    if (regularPrice <= 0) return 0;
    return ((regularPrice - price) / regularPrice) * 100;
  }

  // Calculate savings from regular price
  double getSavings(double regularPrice, int quantity) {
    if (quantity < minQuantity) return 0;
    return (regularPrice - price) * quantity;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ProductPricingTier &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'ProductPricingTier{id: $id, productId: $productId, minQuantity: $minQuantity, price: $price}';
  }
}

// Model untuk response API
class PricingTierResponse {
  final int productId;
  final String productName;
  final bool hasVariants;
  final bool hasTieredPricing;
  final double defaultPrice;
  final int? variantId;
  final String? variantName;
  final List<ProductPricingTier> pricingTiers;

  PricingTierResponse({
    required this.productId,
    required this.productName,
    required this.hasVariants,
    required this.hasTieredPricing,
    required this.defaultPrice,
    this.variantId,
    this.variantName,
    required this.pricingTiers,
  });

  factory PricingTierResponse.fromJson(Map<String, dynamic> json) {
    var tiersJson = json['pricing_tiers'] as List<dynamic>? ?? [];
    List<ProductPricingTier> tiers =
        tiersJson
            .map(
              (tier) =>
                  ProductPricingTier.fromJson(tier as Map<String, dynamic>),
            )
            .toList();

    return PricingTierResponse(
      productId: json['product_id'] as int,
      productName: json['product_name'] as String,
      hasVariants: json['has_variants'] == 1 ? true : false,
      hasTieredPricing: json['has_tiered_pricing'] == 1 ? true : false,
      defaultPrice: (json['default_price'] as num?)?.toDouble() ?? 0.0,
      variantId: json['variant_id'] as int?,
      variantName: json['variant_name'] as String?,
      pricingTiers: tiers,
    );
  }
}
