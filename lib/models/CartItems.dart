import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductInventory.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/models/ProductPricingTier.dart';

// taxamount hanya di deklarasikan, tidak ada di fromjson
class CartItems {
  final Product product;
  final ProductVariant? variant;
  int outletId;
  double quantity; // Jumlah yang dibeli

  double taxAmount;
  double serviceAmount;
  int? taxSettingId;
  String taxType;

  double? sellingPrice;
  double? subtotal;
  double? totalHarga;
  bool isPlusMinusInvisible;
  ProductInventory? inventory;
  ProductPricingTier? appliedTier;

  // ⭐ TAMBAHAN UNTUK MANUAL ITEM
  bool isManual;
  String? manualName;
  double? manualCostPrice;

  // ⭐ TAMBAHAN: Promo fields
  double? promoDiscountAmount;
  int? promotionId;
  Map<String, dynamic>? appliedPromotion;

  CartItems({
    required this.product,
    this.variant,
    required this.outletId,
    this.quantity = 1,

    this.taxAmount = 0,
    this.serviceAmount = 0,
    this.taxSettingId,
    this.taxType = 'exclusive',

    this.sellingPrice,
    required this.subtotal,
    required this.totalHarga,
    required this.isPlusMinusInvisible,
    this.inventory,
    this.appliedTier,
    this.promoDiscountAmount,
    this.promotionId,
    this.appliedPromotion,
    // Default manual false
    this.isManual = false,
    this.manualName,
    this.manualCostPrice,
  });

  factory CartItems.fromJson(Map<String, dynamic> json) {
    // Pastikan field 'product' selalu ada dan valid
    final productJson = json['product'];
    if (productJson == null) {
      throw FormatException('CartItems cannot be created without a Product.');
    }

    // Helper untuk mem-parse sub-object
    T? _parseSubObject<T>(
      dynamic jsonValue,
      T Function(Map<String, dynamic>) fromJson,
    ) {
      if (jsonValue == null) return null;
      if (jsonValue is Map<String, dynamic>) {
        return fromJson(jsonValue);
      }
      return null;
    }

    return CartItems(
      // --- Required Fields ---
      product:
          json['is_manual'] == true
              ? Product(
                id: 0,
                namaProduct: json['manual_name'] ?? 'Item Manual',
                kodeProduct: 'MANUAL',
                isStockTracked: false,
                productType: 'single',
                defaultSellingPrice: 0,
                hasTieredPricing: false,
                hasVariant: false,
                inventories: [],
                inventoryBatch: [],
                isActive: true,
                unitOfMeasure: 'pcs',
                isTaxable: true,
              )
              : Product.fromJson(productJson),
      outletId:
          _toInt(json['outlet_id']) ?? 0, // Asumsi 0 atau harus dijamin ada
      quantity: _toDouble(json['quantity']) ?? 1.0,

      // Catatan: subtotal dan totalHarga dibuat required di constructor,
      // tapi mungkin null dari backend. Jika memang harus ada, gunakan ?? 0.0.
      subtotal: _toDouble(json['subtotal']),
      totalHarga: _toDouble(json['total_amount']),

      isPlusMinusInvisible: json['is_plus_minus_invisible'] ?? false,

      // --- Optional Sub-Objects ---
      variant: _parseSubObject(
        json['product_variant'],
        ProductVariant.fromJson,
      ),
      inventory: _parseSubObject(json['inventory'], ProductInventory.fromJson),
      appliedTier: _parseSubObject(
        json['applied_tier'],
        ProductPricingTier.fromJson,
      ),

      // --- Optional Simple Fields ---
      promoDiscountAmount: _toDouble(json['promo_discount_amount']),
      promotionId: _toInt(json['promotion_id']),

      // Asumsi appliedPromotion adalah Map<String, dynamic>
      appliedPromotion: json['applied_promotion'] as Map<String, dynamic>?,
      // Manual Fields
      // isManual: json['is_manual'] ?? false,
      isManual: parseBool(json['is_manual']),

      manualName: json['manual_name'],
      manualCostPrice: _toDouble(json['manual_cost_price']),
    );
  }

  static bool parseBool(dynamic value) {
    if (value == null) return false;

    if (value is bool) return value;

    if (value is int) return value == 1;

    if (value is String) {
      final v = value.toLowerCase().trim();

      return v == '1' || v == 'true' || v == 'yes' || v == 'y' || v == 'on';
    }

    return false;
  }

  @override
  String toString() {
    return 'CartItems(product: ${product.namaProduct}, quantity: $quantity, subtotal: $subtotal, total harga: $totalHarga, total bayar: $totalHarga, appliedTier: ${appliedTier?.minQuantity}, isPlusMinusInvisible: $isPlusMinusInvisible)';
  }

  Map<String, dynamic> toJson() {
    return {
      'product': product,
      'variant': variant?.toJson(),
      'quantity': quantity,
      'subtotal': subtotal,
      'totalHarga': totalHarga,
      'appliedTier': appliedTier?.toJson(),
      'is_manual': isManual,
      'manual_name': manualName,
      'manual_cost_price': manualCostPrice,
    };
  }

  // Update Identifier agar item manual unik (berdasarkan nama dan harga)
  String getIdentifier() {
    if (isManual) {
      return 'manual_${manualName}_$subtotal';
    }
    if (variant != null) {
      return '${product.id}_variant_${variant!.id}';
    }
    return '${product.id}_outlet_$outletId';
  }

  // Get display name
  String getDisplayName() {
    if (isManual) return manualName ?? manualName!;
    String name = product.namaProduct;
    if (variant != null) {
      name += ' (${variant!.variantName})';
    }
    return name;
  }

  // Get base price (harga dasar sebelum tier pricing)
  double getBasePrice() {
    if (isManual) return product.defaultSellingPrice;
    if (variant != null) return variant!.inventory.sellingPrice;
    return inventory?.sellingPrice ?? 0;
  }

  // Get effective price (harga setelah tier pricing)
  double getEffectivePrice() {
    // if (isManual) return subtotal ?? 0;
    if (appliedTier != null) return appliedTier!.price;
    return getBasePrice();
  }

  // Get price (untuk display)
  double getPrice() => getEffectivePrice();

  // Calculate and apply tier pricing
  ProductPricingTier? calculateApplicableTier() {
    // Tier pricing hanya untuk product tanpa variant
    if (variant != null) return null;

    // Check if product has pricing tiers
    if (product.pricingTiers == null || product.pricingTiers!.isEmpty) {
      return null;
    }

    // Find applicable tier based on quantity
    // Sort tiers by minQuantity descending to get the highest applicable tier
    final sortedTiers = List<ProductPricingTier>.from(product.pricingTiers!)
      ..sort((a, b) => b.minQuantity.compareTo(a.minQuantity));

    for (var tier in sortedTiers) {
      if (quantity >= tier.minQuantity) {
        return tier;
      }
    }

    return null;
  }

  // Recalculate total with tier pricing
  void recalculateTotalWithTier() {
    appliedTier = calculateApplicableTier();
    final effectivePrice = getEffectivePrice();
    totalHarga = effectivePrice * quantity;
    totalHarga = totalHarga; // Default totalAmount sama dengan totalHarga
  }

  // Get stock
  double getStock() {
    if (isManual) return 999999; // Item manual dianggap tak terbatas
    if (variant != null) return variant!.inventory.currentStock;
    return inventory?.currentStock ?? 0;
  }

  // Get SKU
  String? getSku() {
    if (isManual) return 'MANUAL';
    return variant != null ? variant!.sku : product.kodeProduct;
  }

  // Get image
  String? getImage() {
    // Prioritas: variant image → product image
    if (variant != null && variant!.image != null) {
      return variant!.image;
    }
    return product.image;
  }

  // Get savings info (untuk display)
  Map<String, dynamic> getSavingsInfo() {
    if (appliedTier == null) {
      return {'hasSavings': false, 'savings': 0.0, 'tierInfo': ''};
    }

    final basePrice = getBasePrice();
    final tierPrice = appliedTier!.price;
    final savingsPerItem = basePrice - tierPrice;
    final totalSavings = savingsPerItem * quantity;
    final discountPercent = ((savingsPerItem / basePrice) * 100)
        .toStringAsFixed(1);

    return {
      'hasSavings': true,
      'savings': totalSavings,
      'savingsPerItem': savingsPerItem,
      'discountPercent': discountPercent,
      'tierInfo':
          'Hemat ${discountPercent}% (Min ${appliedTier!.minQuantity} pcs)',
      'minQuantity': appliedTier!.minQuantity,
    };
  }

  // Copy with (untuk update)
  CartItems copyWith({
    Product? product,
    ProductVariant? variant,
    int? outletId,
    double? quantity,
    double? subtotal,
    double? totalHarga,
    double? totalAmount,
    bool? isPlusMinusInvisible,
    double? promoDiscountAmount,
    int? promotionId,
    Map<String, dynamic>? appliedPromotion,
    ProductInventory? inventory,
    ProductPricingTier? appliedTier,
    bool? isManual,
    String? manualName,
    double? manualCostPrice,
  }) {
    return CartItems(
      product: product ?? this.product,
      variant: variant ?? this.variant,
      outletId: outletId ?? this.outletId,
      quantity: quantity ?? this.quantity,
      subtotal: subtotal ?? this.subtotal,
      totalHarga: totalHarga ?? this.totalHarga,
      isPlusMinusInvisible: isPlusMinusInvisible ?? this.isPlusMinusInvisible,
      promoDiscountAmount: promoDiscountAmount ?? this.promoDiscountAmount,
      promotionId: promotionId ?? this.promotionId,
      appliedPromotion: appliedPromotion ?? this.appliedPromotion,
      inventory: inventory ?? this.inventory,
      appliedTier: appliedTier ?? this.appliedTier,
      isManual: isManual ?? this.isManual,
      manualName: manualName ?? this.manualName,
      manualCostPrice: manualCostPrice ?? this.manualCostPrice,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is CartItems &&
        other.product.id == product.id &&
        other.variant?.id == variant?.id &&
        other.outletId == outletId;
  }

  @override
  int get hashCode {
    return product.id.hashCode ^
        (variant?.id.hashCode ?? 0) ^
        outletId.hashCode;
  }
}

// Helper functions untuk konversi aman dari dynamic ke tipe spesifik
double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}

int? _toInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
