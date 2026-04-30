class DraftOrder {
  final String id;
  final String? customerName;
  final String? customerPhone;
  final List<DraftCartItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String notes;

  DraftOrder({
    required this.id,
    this.customerName,
    this.customerPhone,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
    this.notes = '',
  });

  int get totalItems =>
      items.fold<int>(0, (sum, item) => sum + (item.quantity.toInt()));

  double get totalPrice =>
      items.fold<double>(0, (sum, item) => sum + item.subtotal);

  String get displayName {
    if (customerName != null && customerName!.isNotEmpty) {
      return customerName!;
    }
    return 'Draft ${createdAt.toString().split('.')[0]}';
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'items': items.map((item) => item.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'notes': notes,
    };
  }

  factory DraftOrder.fromJson(Map<String, dynamic> json) {
    return DraftOrder(
      id: json['id'] ?? '',
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      items:
          (json['items'] as List?)
              ?.map((item) => DraftCartItem.fromJson(item))
              .toList() ??
          [],
      createdAt: DateTime.parse(
        json['createdAt'] ?? DateTime.now().toIso8601String(),
      ),
      updatedAt: DateTime.parse(
        json['updatedAt'] ?? DateTime.now().toIso8601String(),
      ),
      notes: json['notes'] ?? '',
    );
  }
}

class DraftCartItem {
  final String productId;
  final String productName;
  final double sellingPrice;
  final double quantity;
  final String? variantId;
  final String? variantName;
  final double? appliedDiscount;
  final String? appliedPromotionId;
  final int? appliedTierMinQty;

  DraftCartItem({
    required this.productId,
    required this.productName,
    required this.sellingPrice,
    required this.quantity,
    this.variantId,
    this.variantName,
    this.appliedDiscount,
    this.appliedPromotionId,
    this.appliedTierMinQty,
  });

  double get subtotal => sellingPrice * quantity;

  double get totalDiscount => (appliedDiscount ?? 0) * quantity;

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'productName': productName,
      'sellingPrice': sellingPrice,
      'quantity': quantity,
      'variantId': variantId,
      'variantName': variantName,
      'appliedDiscount': appliedDiscount,
      'appliedPromotionId': appliedPromotionId,
      'appliedTierMinQty': appliedTierMinQty,
    };
  }

  factory DraftCartItem.fromJson(Map<String, dynamic> json) {
    return DraftCartItem(
      productId: json['productId'] ?? '',
      productName: json['productName'] ?? '',
      sellingPrice: (json['sellingPrice'] as num?)?.toDouble() ?? 0,
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0,
      variantId: json['variantId'],
      variantName: json['variantName'],
      appliedDiscount: (json['appliedDiscount'] as num?)?.toDouble(),
      appliedPromotionId: json['appliedPromotionId'],
      appliedTierMinQty: json['appliedTierMinQty'],
    );
  }
}
