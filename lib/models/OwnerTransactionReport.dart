import 'package:pos/models/TransactionSummary.dart';

class TransactionHistoryResponse {
  final bool success;
  final TransactionHistoryData data;
  final PaginationData pagination;

  TransactionHistoryResponse({
    required this.success,
    required this.data,
    required this.pagination,
  });

  factory TransactionHistoryResponse.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryResponse(
      success: json['success'] ?? false,
      data: TransactionHistoryData.fromJson(json['data'] ?? {}),
      pagination: PaginationData.fromJson(json['pagination'] ?? {}),
    );
  }
}

class TransactionHistoryData {
  final TransactionSummary summary;
  final List<TransactionListItem> transactions;
  final DateRangeData dateRange;

  TransactionHistoryData({
    required this.summary,
    required this.transactions,
    required this.dateRange,
  });

  factory TransactionHistoryData.fromJson(Map<String, dynamic> json) {
    return TransactionHistoryData(
      summary: TransactionSummary.fromJson(json['summary'] ?? {}),
      transactions:
          (json['transactions'] as List?)
              ?.map((e) => TransactionListItem.fromJson(e))
              .toList() ??
          [],
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
    );
  }
}

class TransactionListItem {
  final int id;
  final String transactionCode;
  final double totalAmount;
  final double netAmount;
  final double totalRefunded;
  final double grossProfit;
  final String paymentMethod;
  final String status;
  final String createdAt;
  final String outletName;
  final String? cashierName;

  TransactionListItem({
    required this.id,
    required this.transactionCode,
    required this.totalAmount,
    required this.netAmount,
    required this.totalRefunded,
    required this.grossProfit,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.outletName,
    this.cashierName,
  });

  factory TransactionListItem.fromJson(Map<String, dynamic> json) {
    return TransactionListItem(
      id: json['id'] ?? 0,
      transactionCode: json['transaction_code'] ?? '',
      totalAmount: double.parse(json['total_amount']),
      netAmount: double.parse(json['net_amount']),
      totalRefunded: double.parse(json['total_refunded']),
      grossProfit: double.parse(json['gross_profit'] ?? 0),
      paymentMethod: json['payment_method'] ?? '',
      status: json['status'] ?? '',
      createdAt: json['created_at'] ?? '',
      outletName: json['outlet_name'] ?? '',
      cashierName: json['cashier_name'],
    );
  }
}

class TransactionDetailResponse {
  final bool success;
  final TransactionDetailData data;

  TransactionDetailResponse({required this.success, required this.data});

  factory TransactionDetailResponse.fromJson(Map<String, dynamic> json) {
    return TransactionDetailResponse(
      success: json['success'] ?? false,
      data: TransactionDetailData.fromJson(json['data'] ?? {}),
    );
  }
}

class TransactionDetailData {
  final TransactionDetail transaction;
  final List<TransactionItemDetail> items;

  TransactionDetailData({required this.transaction, required this.items});

  factory TransactionDetailData.fromJson(Map<String, dynamic> json) {
    try {
      return TransactionDetailData(
        transaction: TransactionDetail.fromJson(json['transaction'] ?? {}),
        items:
            (json['items'] as List?)
                ?.map((e) => TransactionItemDetail.fromJson(e))
                .toList() ??
            [],
      );
    } catch (e, stackTrace) {
      print(e);
      print(stackTrace);
      rethrow;
    }
  }
}

class TransactionDetail {
  final int id;
  final String transactionCode;
  final int? userId;
  final int outletId;
  final String outletName;
  final String? outletCode;
  final String? streetAddress;
  final String? city;
  final String? cashierName;
  final String? cashierRole;
  final double subtotal;
  final double discount;
  final double tax;
  final double totalAmount;
  final double totalCost;
  final double grossProfit;
  final double profitMarginPercentage;
  final String paymentMethod;
  final String? bank;
  final String? ewalletType;
  final double amountPaid;
  final double changeAmount;
  final String status;
  final String? notes;
  final String createdAt;

  TransactionDetail({
    required this.id,
    required this.transactionCode,
    this.userId,
    required this.outletId,
    required this.outletName,
    this.outletCode,
    this.streetAddress,
    this.city,
    this.cashierName,
    this.cashierRole,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.totalAmount,
    required this.totalCost,
    required this.grossProfit,
    required this.profitMarginPercentage,
    required this.paymentMethod,
    this.bank,
    this.ewalletType,
    required this.amountPaid,
    required this.changeAmount,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    return TransactionDetail(
      id: json['id'] ?? 0,
      transactionCode: json['transaction_code'] ?? '',
      userId: json['user_id'],
      outletId: json['outlet_id'] ?? 0,
      outletName: json['outlet_name'] ?? '',
      outletCode: json['outlet_code'],
      streetAddress: json['street_address'],
      city: json['city'],
      cashierName: json['cashier_name'],
      cashierRole: json['cashier_role'],
      subtotal: double.parse(json['subtotal'] ?? 0),
      discount: double.parse(json['discount'] ?? 0),
      tax: (json['tax'] ?? 0).toDouble(),
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      grossProfit: (json['gross_profit'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
      paymentMethod: json['payment_method'] ?? '',
      bank: json['bank'],
      ewalletType: json['ewallet_type'],
      amountPaid: double.parse(json['amount_paid'] ?? 0),
      changeAmount: double.parse(json['change_amount'] ?? 0),
      status: json['status'] ?? '',
      notes: json['notes'],
      createdAt: json['created_at'] ?? '',
    );
  }
}

class TransactionItemDetail {
  final int id;
  final int transactionId;
  final int? productId;
  final int? productVariantId;
  final String productName;
  final String? variantName;
  final String? sku;
  final double basePrice;
  final double sellingPrice;
  final double costPrice;
  final double quantity;
  final String unitOfMeasure;
  final double subtotal;
  final bool hasTierDiscount;
  final int? tierMinQuantity;
  final double? tierPrice;
  final double discountAmount;
  final double promoDiscountAmount;

  final double refundedQuantity;

  TransactionItemDetail({
    required this.id,
    required this.transactionId,
    this.productId,
    this.productVariantId,
    required this.productName,
    this.variantName,
    this.sku,
    required this.basePrice,
    required this.sellingPrice,
    required this.costPrice,
    required this.quantity,
    required this.unitOfMeasure,
    required this.subtotal,
    required this.hasTierDiscount,
    this.tierMinQuantity,
    this.tierPrice,
    required this.discountAmount,
    required this.promoDiscountAmount,
    required this.refundedQuantity,
  });

  factory TransactionItemDetail.fromJson(Map<String, dynamic> json) {
    print("haha : ${json['items']}");
    return TransactionItemDetail(
      id: json['id'] ?? 0,
      transactionId: json['transaction_id'] ?? 0,
      productId: json['product_id'],
      productVariantId: json['product_variant_id'],
      productName: json['product_name'] ?? '',
      variantName: json['variant_name'],
      sku: json['sku'],
      basePrice: double.parse(json['base_price'] ?? 0),
      sellingPrice: double.parse(json['selling_price'] ?? 0),
      costPrice: double.parse(json['cost_price'] ?? 0),
      quantity: double.parse(json['quantity'] ?? 0),
      unitOfMeasure: json['unit_of_measure'] ?? 'pcs',
      subtotal: double.parse(json['subtotal'] ?? 0),
      hasTierDiscount: json['has_tier_discount'] == 1 ? true : false,
      tierMinQuantity: json['tier_min_quantity'],
      tierPrice:
          json['tier_price'] != null
              ? (json['tier_price'] as num).toDouble()
              : null,
      discountAmount: double.parse(json['discount_amount'] ?? 0),
      promoDiscountAmount: double.parse(json['promo_discount_amount'] ?? 0),
      refundedQuantity:
          double.tryParse(json['refunded_quantity'].toString()) ?? 0.0,
    );
  }
}

class DateRangeData {
  final String start;
  final String end;

  DateRangeData({required this.start, required this.end});

  factory DateRangeData.fromJson(Map<String, dynamic> json) {
    return DateRangeData(start: json['start'] ?? '', end: json['end'] ?? '');
  }
}

class PaginationData {
  final int currentPage;
  final int lastPage;
  final int perPage;
  final int total;
  final int? from;
  final int? to;

  PaginationData({
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.total,
    this.from,
    this.to,
  });

  factory PaginationData.fromJson(Map<String, dynamic> json) {
    return PaginationData(
      currentPage: json['current_page'] ?? 1,
      lastPage: json['last_page'] ?? 1,
      perPage: json['per_page'] ?? 20,
      total: json['total'] ?? 0,
      from: json['from'],
      to: json['to'],
    );
  }
  // Computed property
  bool get hasMorePages => currentPage < lastPage;
}
