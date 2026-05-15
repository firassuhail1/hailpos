import 'package:collection/collection.dart';
import 'package:pos/models/Category.dart';
import 'package:pos/models/OutletTaxSettings.dart';
import 'package:pos/models/ProductAttribute.dart';
import 'package:pos/models/ProductBundleItem.dart';
import 'package:pos/models/ProductInventory.dart';
import 'package:pos/models/ProductInventoryBatch.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/models/ProductPricingTier.dart';

class Product {
  final int id;
  final String? kodeProduct;
  final String namaProduct;
  final String productType;
  final String? image;
  double defaultSellingPrice;
  final String unitOfMeasure;
  final double? itemsPerUnit;
  final String? keterangan;
  final String? costingMethod;
  final int? categoryId;
  final bool isActive;
  final bool isStockTracked;
  final bool hasTieredPricing;
  final bool hasVariant;

  // ✅ BUNDLE FIELDS
  final double? bundleServiceFee;
  final List<ProductBundleItem>? bundleItems;

  final List<ProductInventory> inventories;
  ProductInventory? inventory;
  final List<ProductInventoryBatch> inventoryBatch;
  final Category? category;
  final List<ProductVariant>? variants;
  final List<ProductPricingTier>? pricingTiers;
  final List<int>? attributeIds;

  final List<ProductAttribute>? attributes;

  final bool isTaxable;
  final OutletTaxSettings? taxSetting;

  final DateTime? createdAt;
  final DateTime? updatedAt;

  Product({
    required this.id,
    this.kodeProduct,
    required this.namaProduct,
    required this.productType,
    this.image,
    required this.defaultSellingPrice,
    required this.unitOfMeasure,
    this.itemsPerUnit,
    this.keterangan,
    this.costingMethod,
    this.categoryId,
    required this.isActive,
    required this.isStockTracked,
    required this.hasTieredPricing,
    required this.hasVariant,

    // ✅ BUNDLE
    this.bundleServiceFee,
    this.bundleItems,

    required this.inventories,
    this.inventory,
    required this.inventoryBatch,
    this.category,
    this.variants,
    this.pricingTiers,
    this.attributeIds,

    this.attributes,

    required this.isTaxable,
    this.taxSetting,

    this.createdAt,
    this.updatedAt,
  });

  // Helper untuk mendapatkan inventory outlet tertentu
  ProductInventory? getInventoryForOutlet(int? outletId) {
    if (outletId == null) {
      outletId;
    }
    return inventories.firstWhereOrNull(
      (inv) => inv.outletId == outletId && inv.isAvailableInOutlet,
    );
  }

  // Helper untuk mendapatkan harga berdasarkan quantity
  double getPriceByQuantity(double quantity) {
    if (!hasTieredPricing || pricingTiers == null || pricingTiers!.isEmpty) {
      return defaultSellingPrice;
    }

    // Sort tiers by min_quantity descending untuk mendapatkan tier tertinggi yang applicable
    List<ProductPricingTier> sortedTiers = List.from(pricingTiers!);
    sortedTiers.sort((a, b) => b.minQuantity.compareTo(a.minQuantity));

    // Cari tier yang applicable
    for (var tier in sortedTiers) {
      if (quantity >= tier.minQuantity) {
        return tier.price;
      }
    }

    // Jika tidak ada tier yang applicable, return default price
    return defaultSellingPrice;
  }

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

  // Helper untuk calculate potential savings
  double calculatePotentialSavings(double quantity) {
    if (!hasTieredPricing) return 0;

    double regularPrice = defaultSellingPrice * quantity;
    double tieredPrice = getPriceByQuantity(quantity) * quantity;

    return regularPrice - tieredPrice;
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Product && runtimeType == other.runtimeType && id == other.id;

  factory Product.fromJson(Map<String, dynamic> json) {
    print('Parsing Product');

    try {
      List<ProductInventory> items = [];
      try {
        final List<dynamic> decodedItems = json['product_inventories'] ?? [];
        items =
            decodedItems
                .map((item) => ProductInventory.fromJson(item))
                .toList();
      } catch (e) {
        print('Error parsing product inventories: $e');
      }

      List<ProductInventoryBatch> item_batches = [];
      try {
        final List<dynamic> decodedItems = json['batches'] ?? [];
        item_batches =
            decodedItems
                .map((item) => ProductInventoryBatch.fromJson(item))
                .toList();
      } catch (e) {
        print('Error parsing product inventory batches: $e');
      }

      List<ProductVariant>? variantsList;
      try {
        if (json['variants'] != null) {
          final List<dynamic> decodedVariants = json['variants'];
          // print("decode variantsss : ${decodedVariants}");
          variantsList =
              decodedVariants
                  .map((item) => ProductVariant.fromJson(item))
                  .toList();
        }
      } catch (e) {
        print('Error parsing product variants: $e');
      }

      List<ProductPricingTier>? pricingTiersList;
      try {
        if (json['pricing_tiers'] != null) {
          final List<dynamic> decodedTiers = json['pricing_tiers'];
          pricingTiersList =
              decodedTiers
                  .map((item) => ProductPricingTier.fromJson(item))
                  .toList();

          // Sort by min_quantity ascending
          pricingTiersList.sort(
            (a, b) => a.minQuantity.compareTo(b.minQuantity),
          );
        }
      } catch (e) {
        print('Error parsing pricing tiers: $e');
      }

      List<int>? attributeIdsList;
      try {
        // ✅ PRIORITAS 1: Cek apakah ada field attribute_ids langsung
        if (json['attribute_ids'] != null) {
          if (json['attribute_ids'] is String) {
            final decoded = json['attribute_ids'];
            attributeIdsList = List<int>.from(decoded);
          } else if (json['attribute_ids'] is List) {
            attributeIdsList = List<int>.from(json['attribute_ids']);
          }
        }
        // ✅ PRIORITAS 2: Parse dari attributes.pivot jika attribute_ids tidak ada
        else if (json['attributes'] != null && json['attributes'] is List) {
          attributeIdsList =
              (json['attributes'] as List).map((attr) {
                try {
                  // Ambil product_attribute_id dari pivot
                  return attr['pivot']['product_attribute_id'] as int;
                } catch (e) {
                  // Fallback: ambil langsung dari id attribute
                  return attr['id'] as int;
                }
              }).toList();
        }
      } catch (e) {
        print('Error parsing attribute_ids: $e');
      }

      // print("jajaja : ${json['attributes']}");

      return Product(
        id: json['id'] ?? 0,
        kodeProduct: json['kode_product'],
        namaProduct: json['nama_product'] ?? "",
        productType: json['product_type'] ?? "",
        image: json['image'],
        defaultSellingPrice:
            double.tryParse(json['default_selling_price'].toString()) ?? 0,
        unitOfMeasure: json['unit_of_measure'] ?? 'pcs',
        itemsPerUnit:
            double.tryParse((json['items_per_unit']?.toString() ?? '0')) ?? 0,
        keterangan: json['keterangan'],
        costingMethod: json['costing_method'],
        categoryId: json['category_id'],
        isActive: json['is_active'] == 1 || json['is_active'] == true,
        isStockTracked:
            json['is_stock_tracked'] == 1 || json['is_stock_tracked'] == true,
        hasTieredPricing:
            json['has_tiered_pricing'] == 1 ||
            json['has_tiered_pricing'] == true,
        hasVariant: json['has_variants'] == 1 || json['has_variants'] == true,

        // ✅ BUNDLE
        bundleServiceFee:
            json['bundle_service_fee'] != null
                ? double.tryParse(json['bundle_service_fee'].toString())
                : null,
        bundleItems:
            json['bundle_items'] != null
                ? (json['bundle_items'] as List)
                    .map((item) => ProductBundleItem.fromJson(item))
                    .toList()
                : null,

        inventories: items,
        inventory:
            json['inventory'] != null
                ? ProductInventory.fromJson(json['inventory'])
                : null,
        inventoryBatch: item_batches,
        category:
            json['category'] != null
                ? Category.fromJson(json['category'])
                : null,
        variants: variantsList,
        pricingTiers: pricingTiersList,
        attributeIds: attributeIdsList,

        attributes:
            json['attributes'] != null
                ? (json['attributes'] as List)
                    .map((item) => ProductAttribute.fromJson(item))
                    .toList()
                : null,

        isTaxable: json['is_taxable'] == 1 || json['is_taxable'] == true,
        taxSetting:
            json['tax_setting'] != null
                ? OutletTaxSettings.fromJson(json['tax_setting'])
                : null,
        createdAt: DateTime.parse(json['created_at']),
        updatedAt: DateTime.parse(json['updated_at']),
      );
    } catch (e, stackTrace) {
      print("Error parsing Product: $e");
      print("Stack trace: $stackTrace");
      throw e;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kode_product': kodeProduct,
      'nama_product': namaProduct,
      'product_type': productType,
      'image': image,
      'default_selling_price': defaultSellingPrice,
      'unit_of_measure': unitOfMeasure,
      'items_per_unit': itemsPerUnit,
      'keterangan': keterangan,
      'costing_method': costingMethod,
      'category_id': categoryId,
      'is_active': isActive,
      'is_stock_tracked': isStockTracked,
      'has_tiered_pricing': hasTieredPricing,
      'attribute_ids': attributeIds,
      'pricing_tiers': pricingTiers?.map((tier) => tier.toJson()).toList(),
      'variants': variants?.map((variant) => variant.toJson()).toList(),
    };
  }

  // Check if product has variants
  bool hasVariants() {
    return variants != null && variants!.isNotEmpty;
  }

  // Get available variants (in stock)
  List<ProductVariant> getAvailableVariants() {
    if (!hasVariants()) return [];
    return variants!.where((v) => v.isActive && v.hasStock()).toList();
  }

  // Check if has pricing tiers
  bool hasPricingTiers() {
    return hasTieredPricing && pricingTiers != null && pricingTiers!.isNotEmpty;
  }

  // Get formatted tier info for display
  String getTierInfo(double quantity) {
    if (!hasPricingTiers()) return '';

    var currentTier = getApplicableTier(quantity);
    var nextTier = getNextTier(quantity);

    if (currentTier != null) {
      double savings = calculatePotentialSavings(quantity);
      return 'Tier aktif: Min ${currentTier.minQuantity} pcs @ Rp ${currentTier.price.toStringAsFixed(0)} (Hemat Rp ${savings.toStringAsFixed(0)})';
    }

    if (nextTier != null) {
      int qtyNeeded = (nextTier.minQuantity - quantity).toInt();
      double savingsIfReached =
          (defaultSellingPrice - nextTier.price) * nextTier.minQuantity;
      return 'Beli $qtyNeeded lagi untuk tier ${nextTier.minQuantity} pcs @ Rp ${nextTier.price.toStringAsFixed(0)} (Hemat Rp ${savingsIfReached.toStringAsFixed(0)})';
    }

    return '';
  }

  // ✅ HELPER METHOD
  bool isBundle() {
    return productType == 'bundle';
  }
}
