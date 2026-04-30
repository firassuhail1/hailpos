// Transaction History Models with Try-Catch & StackTrace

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
    print('melakukan parsing transaction history response');
    try {
      return TransactionHistoryResponse(
        success: json['success'] ?? false,
        data: TransactionHistoryData.fromJson(json['data'] ?? {}),
        pagination: PaginationData.fromJson(json['pagination'] ?? {}),
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in TransactionHistoryResponse.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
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
    try {
      return TransactionHistoryData(
        summary: TransactionSummary.fromJson(json['summary'] ?? {}),
        transactions:
            (json['transactions'] as List?)
                ?.map((e) => TransactionListItem.fromJson(e))
                .toList() ??
            [],
        dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in TransactionHistoryData.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
  }
}

class TransactionSummary {
  final int totalTransactions;
  final int completedCount;
  final int cancelledCount;
  final int pendingCount;
  final double totalSales;
  final double totalProfit;
  final double avgTransaction;
  final double cancellationRate;

  TransactionSummary({
    required this.totalTransactions,
    required this.completedCount,
    required this.cancelledCount,
    required this.pendingCount,
    required this.totalSales,
    required this.totalProfit,
    required this.avgTransaction,
    required this.cancellationRate,
  });

  factory TransactionSummary.fromJson(Map<String, dynamic> json) {
    try {
      return TransactionSummary(
        totalTransactions: json['total_transactions'] ?? 0,
        completedCount: json['completed_count'] ?? 0,
        cancelledCount: json['cancelled_count'] ?? 0,
        pendingCount: json['pending_count'] ?? 0,
        totalSales: _parseDouble(json['total_sales'], 'total_sales'),
        totalProfit: _parseDouble(json['total_profit'], 'total_profit'),
        avgTransaction: _parseDouble(
          json['avg_transaction'],
          'avg_transaction',
        ),
        cancellationRate: _parseDouble(
          json['cancellation_rate'],
          'cancellation_rate',
        ),
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in TransactionSummary.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
  }
}

class TransactionListItem {
  final int id;
  final String transactionCode;
  final double totalAmount;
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
    required this.grossProfit,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
    required this.outletName,
    this.cashierName,
  });

  factory TransactionListItem.fromJson(Map<String, dynamic> json) {
    try {
      return TransactionListItem(
        id: json['id'] ?? 0,
        transactionCode: json['transaction_code'] ?? '',
        totalAmount: _parseDouble(json['total_amount'], 'total_amount'),
        grossProfit: _parseDouble(json['gross_profit'], 'gross_profit'),
        paymentMethod: json['payment_method'] ?? '',
        status: json['status'] ?? '',
        createdAt: json['created_at'] ?? '',
        outletName: json['outlet_name'] ?? '',
        cashierName: json['cashier_name'],
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in TransactionListItem.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
  }
}

class TransactionDetailResponse {
  final bool success;
  final TransactionDetailData data;

  TransactionDetailResponse({required this.success, required this.data});

  factory TransactionDetailResponse.fromJson(Map<String, dynamic> json) {
    try {
      return TransactionDetailResponse(
        success: json['success'] ?? false,
        data: TransactionDetailData.fromJson(json['data'] ?? {}),
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in TransactionDetailResponse.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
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
      print('❌ ERROR in TransactionDetailData.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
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
    try {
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
        subtotal: _parseDouble(json['subtotal'], 'subtotal'),
        discount: _parseDouble(json['discount'], 'discount'),
        tax: _parseDouble(json['tax'], 'tax'),
        totalAmount: _parseDouble(json['total_amount'], 'total_amount'),
        totalCost: _parseDouble(json['total_cost'], 'total_cost'),
        grossProfit: _parseDouble(json['gross_profit'], 'gross_profit'),
        profitMarginPercentage: _parseDouble(
          json['profit_margin_percentage'],
          'profit_margin_percentage',
        ),
        paymentMethod: json['payment_method'] ?? '',
        bank: json['bank'],
        ewalletType: json['ewallet_type'],
        amountPaid: _parseDouble(json['amount_paid'], 'amount_paid'),
        changeAmount: _parseDouble(json['change_amount'], 'change_amount'),
        status: json['status'] ?? '',
        notes: json['notes'],
        createdAt: json['created_at'] ?? '',
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in TransactionDetail.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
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
  });

  factory TransactionItemDetail.fromJson(Map<String, dynamic> json) {
    try {
      return TransactionItemDetail(
        id: json['id'] ?? 0,
        transactionId: json['transaction_id'] ?? 0,
        productId: json['product_id'],
        productVariantId: json['product_variant_id'],
        productName: json['product_name'] ?? '',
        variantName: json['variant_name'],
        sku: json['sku'],
        basePrice: _parseDouble(json['base_price'], 'base_price'),
        sellingPrice: _parseDouble(json['selling_price'], 'selling_price'),
        costPrice: _parseDouble(json['cost_price'], 'cost_price'),
        quantity: _parseDouble(json['quantity'], 'quantity'),
        unitOfMeasure: json['unit_of_measure'] ?? 'pcs',
        subtotal: _parseDouble(json['subtotal'], 'subtotal'),
        hasTierDiscount: json['has_tier_discount'] ?? false,
        tierMinQuantity: json['tier_min_quantity'],
        tierPrice:
            json['tier_price'] != null
                ? _parseDouble(json['tier_price'], 'tier_price')
                : null,
        discountAmount: _parseDouble(
          json['discount_amount'],
          'discount_amount',
        ),
        promoDiscountAmount: _parseDouble(
          json['promo_discount_amount'],
          'promo_discount_amount',
        ),
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in TransactionItemDetail.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
  }
}

class DateRangeData {
  final String start;
  final String end;

  DateRangeData({required this.start, required this.end});

  factory DateRangeData.fromJson(Map<String, dynamic> json) {
    try {
      return DateRangeData(start: json['start'] ?? '', end: json['end'] ?? '');
    } catch (e, stackTrace) {
      print('❌ ERROR in DateRangeData.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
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
    try {
      return PaginationData(
        currentPage: json['current_page'] ?? 1,
        lastPage: json['last_page'] ?? 1,
        perPage: json['per_page'] ?? 20,
        total: json['total'] ?? 0,
        from: json['from'],
        to: json['to'],
      );
    } catch (e, stackTrace) {
      print('❌ ERROR in PaginationData.fromJson: $e');
      print('📍 StackTrace: $stackTrace');
      print('📦 JSON Data: $json');
      rethrow;
    }
  }

  bool get hasMorePages => currentPage < lastPage;
}

// ========================================
// HELPER FUNCTION - Safe Double Parser
// ========================================

/// Safely parse double with detailed error logging
double _parseDouble(dynamic value, String fieldName) {
  try {
    if (value == null) {
      return 0.0;
    }

    // If already a double, return it
    if (value is double) {
      return value;
    }

    // If it's an int, convert to double
    if (value is int) {
      return value.toDouble();
    }

    // If it's a String, parse it
    if (value is String) {
      if (value.trim().isEmpty) {
        return 0.0;
      }

      final parsed = double.tryParse(value.trim());
      if (parsed == null) {
        print(
          '⚠️ WARNING: Failed to parse "$value" as double for field "$fieldName"',
        );
        return 0.0;
      }
      return parsed;
    }

    // If it's a num, convert to double
    if (value is num) {
      return value.toDouble();
    }

    // Unknown type
    print(
      '⚠️ WARNING: Unknown type ${value.runtimeType} for field "$fieldName", value: $value',
    );
    return 0.0;
  } catch (e, stackTrace) {
    print('❌ ERROR parsing double for field "$fieldName":');
    print('   Value: $value (${value.runtimeType})');
    print('   Error: $e');
    print('   StackTrace: $stackTrace');
    return 0.0;
  }
}
