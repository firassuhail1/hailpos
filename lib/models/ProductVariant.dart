import 'package:collection/collection.dart';
import 'package:pos/models/ProductInventory.dart';
import 'package:pos/models/ProductPricingTier.dart';
import 'package:pos/models/ProductVariantAttribute.dart';

class ProductVariant {
  final int? id;
  final int productId;
  final String sku;
  final String variantName;
  // final double price;
  // final double costPrice;
  // final double stock;
  final double? minStockAlert;
  final String? image;
  final bool isActive;
  final bool hasTieredPricing;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<ProductVariantAttribute> variantAttributes;
  final List<ProductInventory> inventories;
  final ProductInventory inventory;
  final List<ProductPricingTier>? pricingTiers;

  ProductVariant({
    this.id,
    required this.productId,
    required this.sku,
    required this.variantName,
    // required this.price,
    // required this.costPrice,
    // this.stock = 0,
    this.minStockAlert,
    this.image,
    this.isActive = true,
    required this.hasTieredPricing,
    this.createdAt,
    this.updatedAt,
    this.variantAttributes = const [],
    required this.inventories,
    required this.inventory,
    this.pricingTiers,
  });

  // Helper untuk mendapatkan applicable tier
  ProductPricingTier? getApplicableTier(double quantity) {
    if (!hasTieredPricing || pricingTiers == null || pricingTiers!.isEmpty) {
      return null;
    }

    List<ProductPricingTier> sortedTiers = List.from(pricingTiers!);
    sortedTiers.sort((a, b) => b.minQuantity.compareTo(a.minQuantity));

    for (var tier in sortedTiers) {
      if (quantity >= tier.minQuantity) {
        return tier;
      }
    }

    return null;
  }

  // Helper untuk mendapatkan next tier (untuk info ke user)
  ProductPricingTier? getNextTier(double currentQuantity) {
    if (!hasTieredPricing || pricingTiers == null || pricingTiers!.isEmpty) {
      return null;
    }

    List<ProductPricingTier> sortedTiers = List.from(pricingTiers!);
    sortedTiers.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));

    for (var tier in sortedTiers) {
      if (currentQuantity < tier.minQuantity) {
        return tier;
      }
    }

    return null;
  }

  factory ProductVariant.fromJson(Map<String, dynamic> json) {
    print('melakukan parsing product variants...');

    List<ProductPricingTier>? pricingTiersList;
    try {
      if (json['pricing_tiers'] != null) {
        final List<dynamic> decodedTiers = json['pricing_tiers'];
        pricingTiersList =
            decodedTiers
                .map((item) => ProductPricingTier.fromJson(item))
                .toList();

        // Sort by min_quantity ascending
        pricingTiersList.sort((a, b) => a.minQuantity.compareTo(b.minQuantity));
      }
    } catch (e) {
      print('Error parsing pricing tiers: $e');
    }

    List<ProductInventory> items = [];
    try {
      final List<dynamic> decodedItems = json['product_inventories'] ?? [];
      items =
          decodedItems.map((item) => ProductInventory.fromJson(item)).toList();
    } catch (e) {
      print('Error parsing product inventories: $e');
    }

    try {
      return ProductVariant(
        id: json['id'] as int?,
        productId: json['product_id'] as int,
        sku: json['sku'] as String,
        variantName: json['variant_name'] as String,
        // price: double.parse(json['price'].toString()),
        // costPrice: double.parse(json['cost_price'].toString()),
        // stock: json['stock'] != null ? double.parse(json['stock'].toString()) : 0,
        minStockAlert:
            json['min_stock_alert'] != null
                ? double.parse(json['min_stock_alert'].toString())
                : null,
        image: json['image'] as String?,
        isActive: json['is_active'] as bool? ?? true,
        hasTieredPricing:
            json['has_tiered_pricing'] == 1 ||
            json['has_tiered_pricing'] == true,
        createdAt:
            json['created_at'] != null
                ? DateTime.parse(json['created_at'])
                : null,
        updatedAt:
            json['updated_at'] != null
                ? DateTime.parse(json['updated_at'])
                : null,
        variantAttributes:
            (json['variant_attributes'] as List?)
                ?.map(
                  (v) => ProductVariantAttribute.fromJson(
                    v as Map<String, dynamic>,
                  ),
                )
                .toList() ??
            [],
        inventories: items,
        inventory: ProductInventory.fromJson(json['inventory']),
        pricingTiers: pricingTiersList,
      );
    } catch (e, stackTrace) {
      // 🔥 LOG DETAIL ERROR
      print('❌ ProductVariant.fromJson ERROR');
      print('Error: $e');
      print('StackTrace:\n$stackTrace');
      print('JSON DATA:\n$json');

      // lempar ulang biar bisa ditangkap di level atas
      rethrow;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'product_id': productId,
      'sku': sku,
      'variant_name': variantName,
      // 'price': price,
      // 'cost_price': costPrice,
      // 'stock': stock,
      'min_stock_alert': minStockAlert,
      'image': image,
      'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt!.toIso8601String(),
      'variant_attributes': variantAttributes.map((v) => v.toJson()).toList(),
    };
  }

  // Untuk mengirim ke API saat create/update
  Map<String, dynamic> toApiJson() {
    return {
      'sku': sku,
      'variant_name': variantName,
      // 'price': price,
      // 'cost_price': costPrice,
      // 'stock': stock,
      'min_stock_alert': minStockAlert,
      'image': image,
      'is_active': isActive,
      'attribute_values':
          variantAttributes
              .map(
                (v) => {
                  'attribute_id': v.attributeId,
                  'attribute_value_id': v.attributeValueId,
                },
              )
              .toList(),
    };
  }

  // Helper method untuk mendapatkan Map attributeId: valueId
  Map<int, int> get attributeValuesMap {
    return Map.fromEntries(
      variantAttributes.map((v) => MapEntry(v.attributeId, v.attributeValueId)),
    );
  }

  ProductVariant copyWith({
    int? id,
    int? productId,
    String? sku,
    String? variantName,
    double? price,
    double? costPrice,
    double? stock,
    double? minStockAlert,
    String? image,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<ProductVariantAttribute>? variantAttributes,
  }) {
    return ProductVariant(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      sku: sku ?? this.sku,
      variantName: variantName ?? this.variantName,
      // price: price ?? this.price,
      // costPrice: costPrice ?? this.costPrice,
      // stock: stock ?? this.stock,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      image: image ?? this.image,
      isActive: isActive ?? this.isActive,
      hasTieredPricing: hasTieredPricing,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      variantAttributes: variantAttributes ?? this.variantAttributes,
      inventories: inventories,
      inventory: inventory,
    );
  }

  // Helper untuk mendapatkan inventory outlet tertentu
  ProductInventory? getInventoryForOutlet(int outletId) {
    return inventories.firstWhereOrNull(
      (inv) => inv.outletId == outletId && inv.isAvailableInOutlet,
    );
  }

  // Get display name for variant (e.g., "Merah, XL")
  String getDisplayName() {
    if (variantAttributes.isEmpty) {
      return sku;
    }

    return variantAttributes
        .map((attr) => attr.attributeValue?.value ?? '')
        .where((value) => value.isNotEmpty)
        .join(', ');
  }

  // Check if variant has enough stock
  bool hasStock() {
    return inventory.currentStock > 0;
  }
}
