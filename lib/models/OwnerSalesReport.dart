// Helper function untuk konversi aman ke double
double _toDouble(dynamic value) {
  if (value == null) return 0.0;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  if (value is String) {
    return double.tryParse(value) ?? 0.0;
  }
  return 0.0;
}

// Helper function untuk konversi aman ke int
int _toInt(dynamic value) {
  if (value == null) return 0;
  if (value is int) return value;
  if (value is double) return value.toInt();
  if (value is String) {
    return int.tryParse(value) ?? 0;
  }
  return 0;
}

// Models untuk Sales Report

class SalesReportResponse {
  final bool success;
  final SalesReportData data;
  final PaginationData pagination;

  SalesReportResponse({
    required this.success,
    required this.data,
    required this.pagination,
  });

  factory SalesReportResponse.fromJson(Map<String, dynamic> json) {
    return SalesReportResponse(
      success: json['success'] ?? false,
      data: SalesReportData.fromJson(json['data'] ?? {}),
      pagination: PaginationData.fromJson(json['pagination'] ?? {}),
    );
  }
}

class SalesReportData {
  final KPIMetrics kpi;
  final List<PaymentMethodBreakdown> paymentMethods;
  final List<StaffPerformance> topStaff;
  final List<ProductData> topProducts;
  final List<CategoryData> categories;
  final OutletComparisonData outletComparison;
  final List<TimeTrendData> timeTrends;
  final List<TransactionItem> transactions;
  final DateRangeData dateRange;

  SalesReportData({
    required this.kpi,
    required this.paymentMethods,
    required this.topStaff,
    required this.topProducts,
    required this.categories,
    required this.outletComparison,
    required this.timeTrends,
    required this.transactions,
    required this.dateRange,
  });

  factory SalesReportData.fromJson(Map<String, dynamic> json) {
    return SalesReportData(
      kpi: KPIMetrics.fromJson(json['kpi'] ?? {}),
      paymentMethods:
          (json['payment_methods'] as List?)
              ?.map(
                (e) =>
                    PaymentMethodBreakdown.fromJson(e as Map<String, dynamic>),
              )
              .toList() ??
          [],
      topStaff:
          (json['top_staff'] as List?)
              ?.map((e) => StaffPerformance.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      topProducts:
          (json['top_products'] as List?)
              ?.map((e) => ProductData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      categories:
          (json['categories'] as List?)
              ?.map((e) => CategoryData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      outletComparison: OutletComparisonData.fromJson(
        json['outlet_comparison'] ?? {},
      ),
      timeTrends:
          (json['time_trends'] as List?)
              ?.map((e) => TimeTrendData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      transactions:
          (json['transactions'] as List?)
              ?.map((e) => TransactionItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
    );
  }
}

class KPIMetrics {
  final double totalSales;
  final int totalTransactions;
  final double avgTransactionValue;
  final double grossProfit;
  final double totalCost;
  final GrowthData growth;

  KPIMetrics({
    required this.totalSales,
    required this.totalTransactions,
    required this.avgTransactionValue,
    required this.grossProfit,
    required this.totalCost,
    required this.growth,
  });

  factory KPIMetrics.fromJson(Map<String, dynamic> json) {
    return KPIMetrics(
      totalSales: _toDouble(json['total_sales']),
      totalTransactions: _toInt(json['total_transactions']),
      avgTransactionValue: _toDouble(json['avg_transaction_value']),
      grossProfit: _toDouble(json['gross_profit']),
      totalCost: _toDouble(json['total_cost']),
      growth: GrowthData.fromJson(json['growth'] ?? {}),
    );
  }
}

class GrowthData {
  final double totalSales;
  final double totalTransactions;
  final double avgTransactionValue;
  final double grossProfit;

  GrowthData({
    required this.totalSales,
    required this.totalTransactions,
    required this.avgTransactionValue,
    required this.grossProfit,
  });

  factory GrowthData.fromJson(Map<String, dynamic> json) {
    return GrowthData(
      totalSales: _toDouble(json['total_sales']),
      totalTransactions: _toDouble(json['total_transactions']),
      avgTransactionValue: _toDouble(json['avg_transaction_value']),
      grossProfit: _toDouble(json['gross_profit']),
    );
  }
}

class PaymentMethodBreakdown {
  final String paymentMethod;
  final int transactionCount;
  final double totalSales;
  final double grossProfit;

  PaymentMethodBreakdown({
    required this.paymentMethod,
    required this.transactionCount,
    required this.totalSales,
    required this.grossProfit,
  });

  factory PaymentMethodBreakdown.fromJson(Map<String, dynamic> json) {
    return PaymentMethodBreakdown(
      paymentMethod: json['payment_method']?.toString() ?? '',
      transactionCount: _toInt(json['transaction_count']),
      totalSales: _toDouble(json['total_sales']),
      grossProfit: _toDouble(json['gross_profit']),
    );
  }
}

class StaffPerformance {
  final int staffId;
  final String staffName;
  final String role;
  final int transactionCount;
  final double totalSales;
  final double grossProfit;
  final double avgTransaction;
  final double score;

  StaffPerformance({
    required this.staffId,
    required this.staffName,
    required this.role,
    required this.transactionCount,
    required this.totalSales,
    required this.grossProfit,
    required this.avgTransaction,
    required this.score,
  });

  factory StaffPerformance.fromJson(Map<String, dynamic> json) {
    return StaffPerformance(
      staffId: _toInt(json['staff_id']),
      staffName: json['staff_name']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      transactionCount: _toInt(json['transaction_count']),
      totalSales: _toDouble(json['total_sales']),
      grossProfit: _toDouble(json['gross_profit']),
      avgTransaction: _toDouble(json['avg_transaction']),
      score: _toDouble(json['score']),
    );
  }
}

class ProductData {
  final int? productId;
  final String productName;
  final double totalQuantity;
  final double totalRevenue;
  final double totalProfit;

  ProductData({
    this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
  });

  factory ProductData.fromJson(Map<String, dynamic> json) {
    return ProductData(
      productId: json['product_id'] != null ? _toInt(json['product_id']) : null,
      productName: json['product_name']?.toString() ?? '',
      totalQuantity: _toDouble(json['total_quantity']),
      totalRevenue: _toDouble(json['total_revenue']),
      totalProfit: _toDouble(json['total_profit']),
    );
  }
}

class CategoryData {
  final int categoryId;
  final String categoryName;
  final double totalQuantity;
  final double totalRevenue;
  final double totalProfit;

  CategoryData({
    required this.categoryId,
    required this.categoryName,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
  });

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    return CategoryData(
      categoryId: _toInt(json['category_id']),
      categoryName: json['category_name']?.toString() ?? '',
      totalQuantity: _toDouble(json['total_quantity']),
      totalRevenue: _toDouble(json['total_revenue']),
      totalProfit: _toDouble(json['total_profit']),
    );
  }
}

class OutletComparisonData {
  final List<OutletData> outlets;
  final bool showComparison;

  OutletComparisonData({required this.outlets, required this.showComparison});

  factory OutletComparisonData.fromJson(Map<String, dynamic> json) {
    return OutletComparisonData(
      outlets:
          (json['outlets'] as List?)
              ?.map((e) => OutletData.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      showComparison:
          json['show_comparison'] == true || json['show_comparison'] == 'true',
    );
  }
}

class OutletData {
  final int outletId;
  final String outletName;
  final int transactionCount;
  final double totalSales;
  final double grossProfit;
  final double score;

  OutletData({
    required this.outletId,
    required this.outletName,
    required this.transactionCount,
    required this.totalSales,
    required this.grossProfit,
    required this.score,
  });

  factory OutletData.fromJson(Map<String, dynamic> json) {
    return OutletData(
      outletId: _toInt(json['outlet_id']),
      outletName: json['outlet_name']?.toString() ?? '',
      transactionCount: _toInt(json['transaction_count']),
      totalSales: _toDouble(json['total_sales']),
      grossProfit: _toDouble(json['gross_profit']),
      score: _toDouble(json['score']),
    );
  }
}

class TimeTrendData {
  final String period;
  final double totalSales;
  final int transactionCount;
  final double grossProfit;

  TimeTrendData({
    required this.period,
    required this.totalSales,
    required this.transactionCount,
    required this.grossProfit,
  });

  factory TimeTrendData.fromJson(Map<String, dynamic> json) {
    return TimeTrendData(
      period: json['period']?.toString() ?? '',
      totalSales: _toDouble(json['total_sales']),
      transactionCount: _toInt(json['transaction_count']),
      grossProfit: _toDouble(json['gross_profit']),
    );
  }
}

class TransactionItem {
  final int id;
  final String transactionCode;
  final double totalAmount;
  final double grossProfit;
  final String paymentMethod;
  final String createdAt;
  final String outletName;
  final String? cashierName;

  TransactionItem({
    required this.id,
    required this.transactionCode,
    required this.totalAmount,
    required this.grossProfit,
    required this.paymentMethod,
    required this.createdAt,
    required this.outletName,
    this.cashierName,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: _toInt(json['id']),
      transactionCode: json['transaction_code']?.toString() ?? '',
      totalAmount: _toDouble(json['total_amount']),
      grossProfit: _toDouble(json['gross_profit']),
      paymentMethod: json['payment_method']?.toString() ?? '',
      createdAt: json['created_at']?.toString() ?? '',
      outletName: json['outlet_name']?.toString() ?? '',
      cashierName: json['cashier_name']?.toString(),
    );
  }
}

class DateRangeData {
  final String start;
  final String end;

  DateRangeData({required this.start, required this.end});

  factory DateRangeData.fromJson(Map<String, dynamic> json) {
    return DateRangeData(
      start: json['start']?.toString() ?? '',
      end: json['end']?.toString() ?? '',
    );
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
      currentPage:
          _toInt(json['current_page']) == 0 ? 1 : _toInt(json['current_page']),
      lastPage: _toInt(json['last_page']) == 0 ? 1 : _toInt(json['last_page']),
      perPage: _toInt(json['per_page']) == 0 ? 10 : _toInt(json['per_page']),
      total: _toInt(json['total']),
      from: json['from'] != null ? _toInt(json['from']) : null,
      to: json['to'] != null ? _toInt(json['to']) : null,
    );
  }
}
