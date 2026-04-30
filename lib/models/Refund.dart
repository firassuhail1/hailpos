class Refund {
  final int id;
  final String refundCode;
  final int transactionId;
  final String? transactionCode;
  final int outletId;
  final int cashierSessionId;
  final int requestedByUserId;
  final String? requestedByName;
  final int? approvedByUserId;
  final String? approvedByName;
  final String refundType;
  final double subtotalRefund;
  final double taxRefund;
  final double serviceChargeRefund;
  final double totalRefundAmount;
  final String originalPaymentMethod;
  final String refundPaymentMethod;
  final bool restockInventory;
  final String? reason;
  final String status;
  final String? rejectionReason;
  final DateTime? approvedAt;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<RefundItem> items;

  Refund({
    required this.id,
    required this.refundCode,
    required this.transactionId,
    this.transactionCode,
    required this.outletId,
    required this.cashierSessionId,
    required this.requestedByUserId,
    this.requestedByName,
    this.approvedByUserId,
    this.approvedByName,
    required this.refundType,
    required this.subtotalRefund,
    required this.taxRefund,
    required this.serviceChargeRefund,
    required this.totalRefundAmount,
    required this.originalPaymentMethod,
    required this.refundPaymentMethod,
    required this.restockInventory,
    this.reason,
    required this.status,
    this.rejectionReason,
    this.approvedAt,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  factory Refund.fromJson(Map<String, dynamic> json) {
    return Refund(
      id: json['id'],
      refundCode: json['refund_code'],
      transactionId: json['transaction_id'],
      transactionCode: json['transaction']?['transaction_code'],
      outletId: json['outlet_id'],
      cashierSessionId: json['cashier_session_id'],
      requestedByUserId: json['requested_by_user_id'],
      requestedByName: json['requested_by']?['name'],
      approvedByUserId: json['approved_by_user_id'],
      approvedByName: json['approved_by']?['name'],
      refundType: json['refund_type'],
      subtotalRefund: double.parse(json['subtotal_refund'].toString()),
      taxRefund: double.tryParse(json['tax_refund']?.toString() ?? '0') ?? 0.0,
      serviceChargeRefund:
          double.tryParse(json['service_charge_refund']?.toString() ?? '0') ??
          0.0,
      totalRefundAmount:
          double.tryParse(json['total_refund_amount']?.toString() ?? '0') ??
          0.0,
      originalPaymentMethod: json['original_payment_method'],
      refundPaymentMethod: json['refund_payment_method'],
      restockInventory:
          json['restock_inventory'] == 1 || json['restock_inventory'] == true,
      reason: json['reason'],
      status: json['status'],
      rejectionReason: json['rejection_reason'],
      approvedAt:
          json['approved_at'] != null
              ? DateTime.parse(json['approved_at'])
              : null,
      completedAt:
          json['completed_at'] != null &&
                  json['completed_at'].toString().isNotEmpty
              ? DateTime.tryParse(json['completed_at'].toString())
              : null,
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),
      items:
          json['items'] != null
              ? (json['items'] as List)
                  .map((item) => RefundItem.fromJson(item))
                  .toList()
              : [],
    );
  }

  bool get isPending => status == 'pending';
  bool get isApproved => status == 'approved';
  bool get isCompleted => status == 'completed';
  bool get isRejected => status == 'rejected';
  bool get isFullRefund => refundType == 'full';
  bool get isPartialRefund => refundType == 'partial';
}

class RefundItem {
  final int id;
  final int refundId;
  final int transactionItemId;
  final int? productId;
  final int? productVariantId;
  final String productName;
  final String? variantName;
  final double refundQuantity;
  final double originalQuantity;
  final double pricePerUnit;
  final double subtotal;
  final DateTime createdAt;
  final DateTime updatedAt;

  final Refund refund;

  RefundItem({
    required this.id,
    required this.refundId,
    required this.transactionItemId,
    this.productId,
    this.productVariantId,
    required this.productName,
    this.variantName,
    required this.refundQuantity,
    required this.originalQuantity,
    required this.pricePerUnit,
    required this.subtotal,
    required this.createdAt,
    required this.updatedAt,

    // relasi
    required this.refund,
  });

  factory RefundItem.fromJson(Map<String, dynamic> json) {
    return RefundItem(
      id: json['id'],
      refundId: json['refund_id'],
      transactionItemId: json['transaction_item_id'],
      productId: json['product_id'],
      productVariantId: json['product_variant_id'],
      productName: json['product_name'],
      variantName: json['variant_name'],
      refundQuantity: double.parse(json['refund_quantity'].toString()),
      originalQuantity: double.parse(json['original_quantity'].toString()),
      pricePerUnit: double.parse(json['price_per_unit'].toString()),
      subtotal: double.parse(json['subtotal'].toString()),
      createdAt: DateTime.parse(json['created_at']),
      updatedAt: DateTime.parse(json['updated_at']),

      // relasi
      refund: Refund.fromJson(json['refund']),
    );
  }
}

// Model untuk refundable check
class RefundableCheck {
  final bool canRefund;
  final List<String> errors;
  final DateTime refundDeadline;
  final double remainingRefundableAmount;
  final List<RefundableItem> items;
  final RefundSettings settings;

  RefundableCheck({
    required this.canRefund,
    required this.errors,
    required this.refundDeadline,
    required this.remainingRefundableAmount,
    required this.items,
    required this.settings,
  });

  factory RefundableCheck.fromJson(Map<String, dynamic> json) {
    return RefundableCheck(
      canRefund: json['can_refund'],
      errors: List<String>.from(json['errors'] ?? []),
      refundDeadline: DateTime.parse(json['refund_deadline']),
      remainingRefundableAmount: double.parse(
        json['remaining_refundable_amount'].toString(),
      ),
      items:
          (json['items'] as List)
              .map((item) => RefundableItem.fromJson(item))
              .toList(),
      settings: RefundSettings.fromJson(json['transaction_setting']),
    );
  }
}

class RefundableItem {
  final int transactionItemId;
  final int? productId;
  final int? productVariantId;
  final String productName;
  final String? variantName;
  final String? sku;
  final double originalQuantity;
  final double refundedQuantity;
  final double remainingQuantity;
  final double pricePerUnit;
  final double subtotal;
  final String unitOfMeasure;
  final bool canRefund;

  RefundableItem({
    required this.transactionItemId,
    this.productId,
    this.productVariantId,
    required this.productName,
    this.variantName,
    this.sku,
    required this.originalQuantity,
    required this.refundedQuantity,
    required this.remainingQuantity,
    required this.pricePerUnit,
    required this.subtotal,
    required this.unitOfMeasure,
    required this.canRefund,
  });

  factory RefundableItem.fromJson(Map<String, dynamic> json) {
    return RefundableItem(
      transactionItemId: json['transaction_item_id'],
      productId: json['product_id'],
      productVariantId: json['product_variant_id'],
      productName: json['product_name'],
      variantName: json['variant_name'],
      sku: json['sku'],
      originalQuantity: double.parse(json['original_quantity'].toString()),
      refundedQuantity: double.parse(json['refunded_quantity'].toString()),
      remainingQuantity: double.parse(json['remaining_quantity'].toString()),
      pricePerUnit: double.parse(json['price_per_unit'].toString()),
      subtotal: double.parse(json['subtotal'].toString()),
      unitOfMeasure: json['unit_of_measure'],
      canRefund: json['can_refund'],
    );
  }
}

class RefundSettings {
  final int refundDays;
  final bool requireRefundReason;
  final bool autoRefundApproval;

  RefundSettings({
    required this.refundDays,
    required this.requireRefundReason,
    required this.autoRefundApproval,
  });

  factory RefundSettings.fromJson(Map<String, dynamic> json) {
    return RefundSettings(
      refundDays: json['refund_days'],
      requireRefundReason: json['require_refund_reason'],
      autoRefundApproval: json['auto_refund_approval'],
    );
  }
}
