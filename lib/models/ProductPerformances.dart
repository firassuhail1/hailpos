// Product Performance Models

class ProductPerformanceResponse {
  final bool success;
  final ProductPerformanceData data;

  ProductPerformanceResponse({required this.success, required this.data});

  factory ProductPerformanceResponse.fromJson(Map<String, dynamic> json) {
    return ProductPerformanceResponse(
      success: json['success'] ?? false,
      data: ProductPerformanceData.fromJson(json['data'] ?? {}),
    );
  }
}

class ProductPerformanceData {
  final ProductStatistics statistics;
  final List<ProductRanking> topProducts;
  final List<ProductTrend> trends;
  final List<CategoryPerformance> categoryPerformance;
  final List<ProductComparison> comparison;
  final List<InventoryStatus> inventoryStatus;
  final List<SlowMovingProduct> slowMoving;
  final DateRangeData dateRange;

  ProductPerformanceData({
    required this.statistics,
    required this.topProducts,
    required this.trends,
    required this.categoryPerformance,
    required this.comparison,
    required this.inventoryStatus,
    required this.slowMoving,
    required this.dateRange,
  });

  factory ProductPerformanceData.fromJson(Map<String, dynamic> json) {
    return ProductPerformanceData(
      statistics: ProductStatistics.fromJson(json['statistics'] ?? {}),
      topProducts:
          (json['top_products'] as List?)
              ?.map((e) => ProductRanking.fromJson(e))
              .toList() ??
          [],
      trends:
          (json['trends'] as List?)
              ?.map((e) => ProductTrend.fromJson(e))
              .toList() ??
          [],
      categoryPerformance:
          (json['category_performance'] as List?)
              ?.map((e) => CategoryPerformance.fromJson(e))
              .toList() ??
          [],
      comparison:
          (json['comparison'] as List?)
              ?.map((e) => ProductComparison.fromJson(e))
              .toList() ??
          [],
      inventoryStatus:
          (json['inventory_status'] as List?)
              ?.map((e) => InventoryStatus.fromJson(e))
              .toList() ??
          [],
      slowMoving:
          (json['slow_moving'] as List?)
              ?.map((e) => SlowMovingProduct.fromJson(e))
              .toList() ??
          [],
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
    );
  }
}

class ProductStatistics {
  final double totalQuantity;
  final double totalRevenue;
  final double totalProfit;
  final int uniqueProducts;
  final double avgProfitMargin;

  ProductStatistics({
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
    required this.uniqueProducts,
    required this.avgProfitMargin,
  });

  factory ProductStatistics.fromJson(Map<String, dynamic> json) {
    return ProductStatistics(
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      uniqueProducts: json['unique_products'] ?? 0,
      avgProfitMargin: (json['avg_profit_margin'] ?? 0).toDouble(),
    );
  }
}

class ProductRanking {
  final int? productId;
  final String productName;
  final double totalQuantity;
  final double totalRevenue;
  final double totalProfit;
  final double profitMargin;

  ProductRanking({
    this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
    required this.profitMargin,
  });

  factory ProductRanking.fromJson(Map<String, dynamic> json) {
    return ProductRanking(
      productId: json['product_id'],
      productName: json['product_name'] ?? '',
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      profitMargin: (json['profit_margin'] ?? 0).toDouble(),
    );
  }
}

class ProductTrend {
  final int productId;
  final String productName;
  final List<TrendDataPoint> data;

  ProductTrend({
    required this.productId,
    required this.productName,
    required this.data,
  });

  factory ProductTrend.fromJson(Map<String, dynamic> json) {
    return ProductTrend(
      productId: json['product_id'] ?? 0,
      productName: json['product_name'] ?? '',
      data:
          (json['data'] as List?)
              ?.map((e) => TrendDataPoint.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class TrendDataPoint {
  final String period;
  final double totalQuantity;
  final double totalRevenue;

  TrendDataPoint({
    required this.period,
    required this.totalQuantity,
    required this.totalRevenue,
  });

  factory TrendDataPoint.fromJson(Map<String, dynamic> json) {
    return TrendDataPoint(
      period: json['period'] ?? '',
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
    );
  }
}

class CategoryPerformance {
  final int categoryId;
  final String categoryName;
  final double totalQuantity;
  final double totalRevenue;
  final double totalProfit;
  final int productCount;

  CategoryPerformance({
    required this.categoryId,
    required this.categoryName,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
    required this.productCount,
  });

  factory CategoryPerformance.fromJson(Map<String, dynamic> json) {
    return CategoryPerformance(
      categoryId: json['category_id'] ?? 0,
      categoryName: json['category_name'] ?? '',
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      productCount: json['product_count'] ?? 0,
    );
  }
}

class ProductComparison {
  final int? productId;
  final String productName;
  final double totalQuantity;
  final double totalProfit;
  final double totalRevenue;

  ProductComparison({
    this.productId,
    required this.productName,
    required this.totalQuantity,
    required this.totalProfit,
    required this.totalRevenue,
  });

  factory ProductComparison.fromJson(Map<String, dynamic> json) {
    return ProductComparison(
      productId: json['product_id'],
      productName: json['product_name'] ?? '',
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
    );
  }
}

class InventoryStatus {
  final String status;
  final int count;
  final List<InventoryProduct> products;

  InventoryStatus({
    required this.status,
    required this.count,
    required this.products,
  });

  factory InventoryStatus.fromJson(Map<String, dynamic> json) {
    return InventoryStatus(
      status: json['status'] ?? '',
      count: json['count'] ?? 0,
      products:
          (json['products'] as List?)
              ?.map((e) => InventoryProduct.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class InventoryProduct {
  final int productId;
  final String productName;
  final String variantName;
  final double stock;
  final double minStockAlert;

  InventoryProduct({
    required this.productId,
    required this.productName,
    required this.variantName,
    required this.stock,
    required this.minStockAlert,
  });

  factory InventoryProduct.fromJson(Map<String, dynamic> json) {
    return InventoryProduct(
      productId: json['product_id'] ?? 0,
      productName: json['product_name'] ?? '',
      variantName: json['variant_name'] ?? '',
      stock: (json['stock'] ?? 0).toDouble(),
      minStockAlert: (json['min_stock_alert'] ?? 0).toDouble(),
    );
  }
}

class SlowMovingProduct {
  final int? productId;
  final String productName;
  final double totalQuantity;

  SlowMovingProduct({
    this.productId,
    required this.productName,
    required this.totalQuantity,
  });

  factory SlowMovingProduct.fromJson(Map<String, dynamic> json) {
    return SlowMovingProduct(
      productId: json['product_id'],
      productName: json['product_name'] ?? '',
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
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

// Product Detail Models
class ProductDetailResponse {
  final bool success;
  final ProductDetailData data;

  ProductDetailResponse({required this.success, required this.data});

  factory ProductDetailResponse.fromJson(Map<String, dynamic> json) {
    return ProductDetailResponse(
      success: json['success'] ?? false,
      data: ProductDetailData.fromJson(json['data'] ?? {}),
    );
  }
}

class ProductDetailData {
  final dynamic product;
  final ProductDetailStatistics statistics;
  final List<TrendDataPoint> trends;
  final List<VariantBreakdown>? variantBreakdown;
  final List<OutletPerformance> outletPerformance;

  ProductDetailData({
    required this.product,
    required this.statistics,
    required this.trends,
    this.variantBreakdown,
    required this.outletPerformance,
  });

  factory ProductDetailData.fromJson(Map<String, dynamic> json) {
    return ProductDetailData(
      product: json['product'],
      statistics: ProductDetailStatistics.fromJson(json['statistics'] ?? {}),
      trends:
          (json['trends'] as List?)
              ?.map((e) => TrendDataPoint.fromJson(e))
              .toList() ??
          [],
      variantBreakdown:
          json['variant_breakdown'] != null
              ? (json['variant_breakdown'] as List)
                  .map((e) => VariantBreakdown.fromJson(e))
                  .toList()
              : null,
      outletPerformance:
          (json['outlet_performance'] as List?)
              ?.map((e) => OutletPerformance.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ProductDetailStatistics {
  final double totalQuantity;
  final double totalRevenue;
  final double totalProfit;
  final double avgPrice;
  final int transactionCount;

  ProductDetailStatistics({
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalProfit,
    required this.avgPrice,
    required this.transactionCount,
  });

  factory ProductDetailStatistics.fromJson(Map<String, dynamic> json) {
    return ProductDetailStatistics(
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      avgPrice: (json['avg_price'] ?? 0).toDouble(),
      transactionCount: json['transaction_count'] ?? 0,
    );
  }
}

class VariantBreakdown {
  final int? variantId;
  final String variantName;
  final double totalQuantity;
  final double totalRevenue;

  VariantBreakdown({
    this.variantId,
    required this.variantName,
    required this.totalQuantity,
    required this.totalRevenue,
  });

  factory VariantBreakdown.fromJson(Map<String, dynamic> json) {
    return VariantBreakdown(
      variantId: json['variant_id'],
      variantName: json['variant_name'] ?? '',
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
    );
  }
}

class OutletPerformance {
  final int outletId;
  final String outletName;
  final double totalQuantity;
  final double totalRevenue;

  OutletPerformance({
    required this.outletId,
    required this.outletName,
    required this.totalQuantity,
    required this.totalRevenue,
  });

  factory OutletPerformance.fromJson(Map<String, dynamic> json) {
    return OutletPerformance(
      outletId: json['outlet_id'] ?? 0,
      outletName: json['outlet_name'] ?? '',
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
    );
  }
}
