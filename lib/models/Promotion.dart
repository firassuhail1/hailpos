import 'package:pos/models/Product.dart';
import 'package:pos/models/ProductVariant.dart';
import 'package:pos/models/User.dart';

class Promotion {
  final int id;
  final String promotionCode;
  final String promotionName;
  final String? description;

  final String promotionType;
  final String discountType;

  final double discountValue;
  final double? minimumPurchase;
  final double? maximumDiscount;

  final int? usageLimit;
  final int usageCount;
  final int? usagePerCustomer;

  final DateTime startDate;
  final DateTime endDate;

  final List<int>? applicableDays;
  final String? applicableStartTime;
  final String? applicableEndTime;

  final String eventType;
  final String? eventName;

  final int priority;
  final bool canStack;
  final bool isRecurring;
  final Map<String, dynamic>? recurrencePattern;
  bool isActive;
  final bool showOnPos;

  final int outletId;
  final int? createdBy;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  // relations
  final List<PromotionProduct>? promotionProducts;
  final List<PromotionCategory>? promotionCategories;
  final User? creator;

  Promotion({
    required this.id,
    required this.promotionCode,
    required this.promotionName,
    this.description,
    required this.promotionType,
    required this.discountType,
    required this.discountValue,
    this.minimumPurchase,
    this.maximumDiscount,
    this.usageLimit,
    required this.usageCount,
    this.usagePerCustomer,
    required this.startDate,
    required this.endDate,
    this.applicableDays,
    this.applicableStartTime,
    this.applicableEndTime,
    required this.eventType,
    this.eventName,
    required this.priority,
    required this.canStack,
    required this.isRecurring,
    this.recurrencePattern,
    required this.isActive,
    required this.showOnPos,
    required this.outletId,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.promotionProducts,
    this.promotionCategories,
    this.creator,
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    return Promotion(
      id: json['id'],
      promotionCode: json['promotion_code'],
      promotionName: json['promotion_name'],
      description: json['description'],
      promotionType: json['promotion_type'],
      discountType: json['discount_type'],
      discountValue: double.parse(json['discount_value'].toString()),
      minimumPurchase:
          json['minimum_purchase'] != null
              ? double.parse(json['minimum_purchase'].toString())
              : null,
      maximumDiscount:
          json['maximum_discount'] != null
              ? double.parse(json['maximum_discount'].toString())
              : null,
      usageLimit: json['usage_limit'],
      usageCount: json['usage_count'] ?? 0,
      usagePerCustomer: json['usage_per_customer'],
      startDate: DateTime.parse(json['start_date']).toLocal(),
      endDate: DateTime.parse(json['end_date']).toLocal(),
      applicableDays:
          json['applicable_days'] != null
              ? List<int>.from(json['applicable_days'])
              : null,
      applicableStartTime: json['applicable_start_time'],
      applicableEndTime: json['applicable_end_time'],
      eventType: json['event_type'],
      eventName: json['event_name'],
      priority: json['priority'] ?? 0,
      canStack: json['can_stack'] == true || json['can_stack'] == 1,
      isRecurring: json['is_recurring'] == true,
      recurrencePattern: json['recurrence_pattern'],
      isActive: json['is_active'] == true || json['is_active'] == 1,
      showOnPos: json['show_on_pos'] == true || json['show_on_pos'] == 1,
      outletId: json['outlet_id'],
      createdBy: json['created_by'],
      createdAt:
          json['created_at'] != null
              ? DateTime.parse(json['created_at']).toLocal()
              : null,
      updatedAt:
          json['updated_at'] != null
              ? DateTime.parse(json['updated_at']).toLocal()
              : null,
      deletedAt:
          json['deleted_at'] != null
              ? DateTime.parse(json['deleted_at']).toLocal()
              : null,
      promotionProducts:
          json['promotion_products'] != null
              ? (json['promotion_products'] as List)
                  .map((e) => PromotionProduct.fromJson(e))
                  .toList()
              : null,
      promotionCategories:
          json['promotion_categories'] != null
              ? (json['promotion_categories'] as List)
                  .map((e) => PromotionCategory.fromJson(e))
                  .toList()
              : null,
      creator: json['creator'] != null ? User.fromJson(json['creator']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'promotion_code': promotionCode,
      'promotion_name': promotionName,
      'description': description,
      'promotion_type': promotionType,
      'discount_type': discountType,
      'discount_value': discountValue,
      'minimum_purchase': minimumPurchase,
      'maximum_discount': maximumDiscount,
      'usage_limit': usageLimit,
      'usage_count': usageCount,
      'usage_per_customer': usagePerCustomer,
      'start_date': startDate.toIso8601String(),
      'end_date': endDate.toIso8601String(),
      'applicable_days': applicableDays,
      'applicable_start_time': applicableStartTime,
      'applicable_end_time': applicableEndTime,
      'event_type': eventType,
      'event_name': eventName,
      'priority': priority,
      'can_stack': canStack,
      'is_active': isActive,
      'show_on_pos': showOnPos,
      'outlet_id': outletId,
      'created_by': createdBy,
    };
  }

  // Helper: Get label untuk UI
  String getLabel() {
    if (discountType == 'percentage') {
      return "${discountValue.toStringAsFixed(0)}% OFF";
    }
    if (discountType == 'fixed_amount') {
      return "Diskon Rp ${discountValue.toStringAsFixed(0)}";
    }
    if (discountType == 'buy_x_get_y') {
      return "Buy X Get Y";
    }
    return promotionName;
  }

  // Helper: Check if promotion is flash sale
  bool isFlashSale() {
    return eventType == 'flash_sale' &&
        applicableStartTime != null &&
        applicableEndTime != null;
  }

  // Helper: Get remaining time for flash sale
  Duration? getRemainingTime() {
    if (!isFlashSale()) return null;

    final now = DateTime.now();
    final endTime = DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(applicableEndTime!.split(':')[0]),
      int.parse(applicableEndTime!.split(':')[1]),
    );

    if (now.isAfter(endTime)) return null;
    return endTime.difference(now);
  }
}

class PromotionProduct {
  final int id;
  final int promotionId;
  final int productId;
  final int? productVariantId;
  final int? buyQuantity;
  final int? getQuantity;
  final int? freeProductId;
  final int? freeVariantId;

  // relationships
  final Product? product;
  final ProductVariant? variant;
  final Product? freeProduct;
  final ProductVariant? freeVariant;

  PromotionProduct({
    required this.id,
    required this.promotionId,
    required this.productId,
    this.productVariantId,
    this.buyQuantity,
    this.getQuantity,
    this.freeProductId,
    this.freeVariantId,
    this.product,
    this.variant,
    this.freeProduct,
    this.freeVariant,
  });

  factory PromotionProduct.fromJson(Map<String, dynamic> json) {
    try {
      return PromotionProduct(
        id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
        promotionId:
            json['promotion_id'] is int
                ? json['promotion_id']
                : int.parse(json['promotion_id'].toString()),
        productId:
            json['product_id'] is int
                ? json['product_id']
                : int.parse(json['product_id'].toString()),
        productVariantId:
            json['product_variant_id'] != null
                ? int.tryParse(json['product_variant_id'].toString())
                : null,
        buyQuantity:
            json['buy_quantity'] != null
                ? int.tryParse(json['buy_quantity'].toString())
                : null,
        getQuantity:
            json['get_quantity'] != null
                ? int.tryParse(json['get_quantity'].toString())
                : null,
        freeProductId:
            json['free_product_id'] != null
                ? int.tryParse(json['free_product_id'].toString())
                : null,
        freeVariantId:
            json['free_variant_id'] != null
                ? int.tryParse(json['free_variant_id'].toString())
                : null,
        // Relationship parsing
        product:
            json['product'] != null ? Product.fromJson(json['product']) : null,
        variant:
            json['variant'] != null
                ? ProductVariant.fromJson(json['variant'])
                : null,
        freeProduct:
            json['free_product'] != null
                ? Product.fromJson(json['free_product'])
                : null,
        freeVariant:
            json['free_variant'] != null
                ? ProductVariant.fromJson(json['free_variant'])
                : null,
      );
    } catch (e, stacktrace) {
      print('Error parsing PromotionProduct: $e');
      print('Stacktrace: $stacktrace');
      // Mengembalikan objek dummy/error agar aplikasi tidak crash
      return PromotionProduct(id: 0, promotionId: 0, productId: 0);
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'promotion_id': promotionId,
      'product_id': productId,
      'product_variant_id': productVariantId,
      'buy_quantity': buyQuantity,
      'get_quantity': getQuantity,
      'free_product_id': freeProductId,
      'free_variant_id': freeVariantId,
      'product': product?.toJson(),
      'variant': variant?.toJson(),
    };
  }
}

class PromotionCategory {
  final int id;
  final int promotionId;
  final int categoryId;

  PromotionCategory({
    required this.id,
    required this.promotionId,
    required this.categoryId,
  });

  factory PromotionCategory.fromJson(Map<String, dynamic> json) {
    return PromotionCategory(
      id: json['id'],
      promotionId: json['promotion_id'],
      categoryId: json['category_id'],
    );
  }
}

// Model untuk applied promotion result
class AppliedPromotion {
  final int id;
  final String code;
  final String name;
  final String type;
  final String label;
  final double discountAmount;

  AppliedPromotion({
    required this.id,
    required this.code,
    required this.name,
    required this.type,
    required this.label,
    required this.discountAmount,
  });

  factory AppliedPromotion.fromJson(Map<String, dynamic> json) {
    return AppliedPromotion(
      id: json['id'],
      code: json['code'],
      name: json['name'],
      type: json['type'],
      label: json['label'],
      discountAmount:
          json['discount_amount'] != null
              ? double.parse(json['discount_amount'].toString())
              : 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'code': code,
      'name': name,
      'type': type,
      'label': label,
      'discount_amount': discountAmount,
    };
  }
}

// Model untuk cart promotion result
class CartPromotionResult {
  final List<Map<String, dynamic>> items;
  final double cartDiscount;
  final double totalDiscount;
  final List<Map<String, dynamic>> appliedPromotions;
  final List<FreeItem> freeItems; // 🆕 Free items dari Buy X Get Y
  final double subtotal;
  final double grandTotal;

  CartPromotionResult({
    required this.items,
    required this.cartDiscount,
    required this.totalDiscount,
    required this.appliedPromotions,
    required this.freeItems,
    required this.subtotal,
    required this.grandTotal,
  });

  factory CartPromotionResult.fromJson(Map<String, dynamic> json) {
    return CartPromotionResult(
      items: List<Map<String, dynamic>>.from(json['items'] ?? []),
      cartDiscount: _toDouble(json['cart_discount']),
      totalDiscount: _toDouble(json['total_discount']),
      appliedPromotions: List<Map<String, dynamic>>.from(
        json['applied_promotions'] ?? [],
      ),
      freeItems:
          (json['free_items'] as List?)
              ?.map((item) => FreeItem.fromJson(item))
              .toList() ??
          [],
      subtotal: _toDouble(json['subtotal']),
      grandTotal: _toDouble(json['grand_total']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  bool get hasFreeItems => freeItems.isNotEmpty;

  int get totalFreeItemsQuantity =>
      freeItems.fold(0, (sum, item) => sum + item.quantity);
}

// 🆕 Model untuk Free Item
class FreeItem {
  final int productId;
  final String productName;
  final int? variantId;
  final String? variantName;
  final String? sku;
  final int quantity;
  final double basePrice;
  final double sellingPrice; // Always 0 for free items
  final double originalPrice;
  final double discountAmount;
  final double finalPrice; // Always 0 for free items
  final bool isFreeItem; // Always true
  final int promotionId;
  final String promotionCode;
  final String promotionName;
  final String note;

  FreeItem({
    required this.productId,
    required this.productName,
    this.variantId,
    this.variantName,
    this.sku,
    required this.quantity,
    required this.basePrice,
    required this.sellingPrice,
    required this.originalPrice,
    required this.discountAmount,
    required this.finalPrice,
    required this.isFreeItem,
    required this.promotionId,
    required this.promotionCode,
    required this.promotionName,
    required this.note,
  });

  factory FreeItem.fromJson(Map<String, dynamic> json) {
    return FreeItem(
      productId: json['product_id'] ?? 0,
      productName: json['product_name'] ?? '',
      variantId: json['variant_id'],
      variantName: json['variant_name'],
      sku: json['sku'],
      quantity: json['quantity'] ?? 0,
      basePrice: _toDouble(json['base_price']),
      sellingPrice: _toDouble(json['selling_price']),
      originalPrice: _toDouble(json['original_price']),
      discountAmount: _toDouble(json['discount_amount']),
      finalPrice: _toDouble(json['final_price']),
      isFreeItem: json['is_free_item'] ?? true,
      promotionId: json['promotion_id'] ?? 0,
      promotionCode: json['promotion_code'] ?? '',
      promotionName: json['promotion_name'] ?? '',
      note: json['note'] ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  String get displayName {
    if (variantName != null && variantName!.isNotEmpty) {
      return '$productName - $variantName';
    }
    return productName;
  }
}
