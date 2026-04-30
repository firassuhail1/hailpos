class PromotionReport {
  final OverviewMetrics overview;
  final ComparisonMetrics comparison;
  final List<PromotionBreakdown> promotionBreakdown;
  final List<TopProduct> topProducts;
  final List<DailyTrend> dailyTrends;
  final ProfitAnalysis profitAnalysis;
  final FiltersApplied filtersApplied;

  PromotionReport({
    required this.overview,
    required this.comparison,
    required this.promotionBreakdown,
    required this.topProducts,
    required this.dailyTrends,
    required this.profitAnalysis,
    required this.filtersApplied,
  });

  factory PromotionReport.fromJson(Map<String, dynamic> json) {
    return PromotionReport(
      overview: OverviewMetrics.fromJson(json['overview']),
      comparison: ComparisonMetrics.fromJson(json['comparison']),
      promotionBreakdown:
          (json['promotion_breakdown'] as List)
              .map((e) => PromotionBreakdown.fromJson(e))
              .toList(),
      topProducts:
          (json['top_products'] as List)
              .map((e) => TopProduct.fromJson(e))
              .toList(),
      dailyTrends:
          (json['daily_trends'] as List)
              .map((e) => DailyTrend.fromJson(e))
              .toList(),
      profitAnalysis: ProfitAnalysis.fromJson(json['profit_analysis']),
      filtersApplied: FiltersApplied.fromJson(json['filters_applied']),
    );
  }
}

class OverviewMetrics {
  final int totalTransactionsWithPromo;
  final double totalItemsSold;
  final double totalSales;
  final double totalDiscountGiven;
  final double netSalesAfterDiscount;
  final double totalProfit;
  final double totalCost;
  final double profitMarginPercentage;
  final double roiPercentage;
  final double avgTransactionValue;
  final double avgDiscountPerTransaction;

  OverviewMetrics({
    required this.totalTransactionsWithPromo,
    required this.totalItemsSold,
    required this.totalSales,
    required this.totalDiscountGiven,
    required this.netSalesAfterDiscount,
    required this.totalProfit,
    required this.totalCost,
    required this.profitMarginPercentage,
    required this.roiPercentage,
    required this.avgTransactionValue,
    required this.avgDiscountPerTransaction,
  });

  factory OverviewMetrics.fromJson(Map<String, dynamic> json) {
    return OverviewMetrics(
      totalTransactionsWithPromo: json['total_transactions_with_promo'] ?? 0,
      totalItemsSold: (json['total_items_sold'] ?? 0).toDouble(),
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalDiscountGiven: (json['total_discount_given'] ?? 0).toDouble(),
      netSalesAfterDiscount: (json['net_sales_after_discount'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
      roiPercentage: (json['roi_percentage'] ?? 0).toDouble(),
      avgTransactionValue: (json['avg_transaction_value'] ?? 0).toDouble(),
      avgDiscountPerTransaction:
          (json['avg_discount_per_transaction'] ?? 0).toDouble(),
    );
  }
}

class ComparisonMetrics {
  final MetricsData withPromotion;
  final MetricsData withoutPromotion;
  final DifferenceData difference;

  ComparisonMetrics({
    required this.withPromotion,
    required this.withoutPromotion,
    required this.difference,
  });

  factory ComparisonMetrics.fromJson(Map<String, dynamic> json) {
    print(json['with_promotion']);
    return ComparisonMetrics(
      withPromotion: MetricsData.fromJson(json['with_promotion']),
      withoutPromotion: MetricsData.fromJson(json['without_promotion']),
      difference: DifferenceData.fromJson(json['difference']),
    );
  }
}

class MetricsData {
  final int transactionCount;
  final double totalSales;
  final double? totalDiscount;
  final double? netSales;
  final double totalProfit;
  final double totalQty;
  final double avgTransactionValue;
  final double profitMarginPercentage;

  MetricsData({
    required this.transactionCount,
    required this.totalSales,
    this.totalDiscount,
    this.netSales,
    required this.totalProfit,
    required this.totalQty,
    required this.avgTransactionValue,
    required this.profitMarginPercentage,
  });

  factory MetricsData.fromJson(Map<String, dynamic> json) {
    return MetricsData(
      transactionCount: json['transaction_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalDiscount:
          json['total_discount'] != null
              ? (json['total_discount'] as num).toDouble()
              : null,
      netSales:
          json['net_sales'] != null
              ? (json['net_sales'] as num).toDouble()
              : null,
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalQty: (json['total_qty'] ?? 0).toDouble(),
      avgTransactionValue: (json['avg_transaction_value'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
    );
  }
}

class DifferenceData {
  final int transactionCount;
  final double avgTransactionValue;
  final double profitMarginPercentage;

  DifferenceData({
    required this.transactionCount,
    required this.avgTransactionValue,
    required this.profitMarginPercentage,
  });

  factory DifferenceData.fromJson(Map<String, dynamic> json) {
    return DifferenceData(
      transactionCount: json['transaction_count'] ?? 0,
      avgTransactionValue: (json['avg_transaction_value'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
    );
  }
}

class PromotionBreakdown {
  final int promotionId;
  final String promotionCode;
  final String promotionName;
  final String discountType;
  final String promotionType;
  final int usageCount;
  final double totalItems;
  final double totalSales;
  final double totalDiscount;
  final double netSales;
  final double totalProfit;
  final double profitMarginPercentage;
  final double roiPercentage;
  final double avgDiscountPerUse;

  PromotionBreakdown({
    required this.promotionId,
    required this.promotionCode,
    required this.promotionName,
    required this.discountType,
    required this.promotionType,
    required this.usageCount,
    required this.totalItems,
    required this.totalSales,
    required this.totalDiscount,
    required this.netSales,
    required this.totalProfit,
    required this.profitMarginPercentage,
    required this.roiPercentage,
    required this.avgDiscountPerUse,
  });

  factory PromotionBreakdown.fromJson(Map<String, dynamic> json) {
    return PromotionBreakdown(
      promotionId: json['promotion_id'] ?? 0,
      promotionCode: json['promotion_code'] ?? '',
      promotionName: json['promotion_name'] ?? '',
      discountType: json['discount_type'] ?? '',
      promotionType: json['promotion_type'] ?? '',
      usageCount: json['usage_count'] ?? 0,
      totalItems: (json['total_items'] ?? 0).toDouble(),
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      netSales: (json['net_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
      roiPercentage: (json['roi_percentage'] ?? 0).toDouble(),
      avgDiscountPerUse: (json['avg_discount_per_use'] ?? 0).toDouble(),
    );
  }
}

class TopProduct {
  final int? productId;
  final String productName;
  final String? variantName;
  final int transactionCount;
  final double totalQtySold;
  final double totalSales;
  final double totalDiscount;
  final double netSales;
  final double totalProfit;
  final double profitMarginPercentage;
  final double avgBasePrice;
  final double avgFinalPrice;
  final double avgDiscountPercentage;

  TopProduct({
    this.productId,
    required this.productName,
    this.variantName,
    required this.transactionCount,
    required this.totalQtySold,
    required this.totalSales,
    required this.totalDiscount,
    required this.netSales,
    required this.totalProfit,
    required this.profitMarginPercentage,
    required this.avgBasePrice,
    required this.avgFinalPrice,
    required this.avgDiscountPercentage,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      productId: json['product_id'],
      productName: json['product_name'] ?? '',
      variantName: json['variant_name'],
      transactionCount: json['transaction_count'] ?? 0,
      totalQtySold: (json['total_qty_sold'] ?? 0).toDouble(),
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      netSales: (json['net_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
      avgBasePrice: (json['avg_base_price'] ?? 0).toDouble(),
      avgFinalPrice: (json['avg_final_price'] ?? 0).toDouble(),
      avgDiscountPercentage: (json['avg_discount_percentage'] ?? 0).toDouble(),
    );
  }
}

class DailyTrend {
  final String date;
  final int transactionCount;
  final double totalItems;
  final double totalSales;
  final double totalDiscount;
  final double netSales;
  final double totalProfit;
  final double profitMarginPercentage;

  DailyTrend({
    required this.date,
    required this.transactionCount,
    required this.totalItems,
    required this.totalSales,
    required this.totalDiscount,
    required this.netSales,
    required this.totalProfit,
    required this.profitMarginPercentage,
  });

  factory DailyTrend.fromJson(Map<String, dynamic> json) {
    return DailyTrend(
      date: json['date'] ?? '',
      transactionCount: json['transaction_count'] ?? 0,
      totalItems: (json['total_items'] ?? 0).toDouble(),
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      netSales: (json['net_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
    );
  }
}

class ProfitAnalysis {
  final List<ProfitByType> byPromotionType;
  final List<ProfitByType> byDiscountType;

  ProfitAnalysis({required this.byPromotionType, required this.byDiscountType});

  factory ProfitAnalysis.fromJson(Map<String, dynamic> json) {
    return ProfitAnalysis(
      byPromotionType:
          (json['by_promotion_type'] as List)
              .map((e) => ProfitByType.fromJson(e, isPromotionType: true))
              .toList(),
      byDiscountType:
          (json['by_discount_type'] as List)
              .map((e) => ProfitByType.fromJson(e, isPromotionType: false))
              .toList(),
    );
  }
}

class ProfitByType {
  final String type;
  final String typeLabel;
  final double totalSales;
  final double totalDiscount;
  final double netSales;
  final double totalProfit;
  final double totalCost;
  final double profitMarginPercentage;
  final double roiPercentage;

  ProfitByType({
    required this.type,
    required this.typeLabel,
    required this.totalSales,
    required this.totalDiscount,
    required this.netSales,
    required this.totalProfit,
    required this.totalCost,
    required this.profitMarginPercentage,
    required this.roiPercentage,
  });

  factory ProfitByType.fromJson(
    Map<String, dynamic> json, {
    required bool isPromotionType,
  }) {
    final typeKey = isPromotionType ? 'promotion_type' : 'discount_type';
    return ProfitByType(
      type: json[typeKey] ?? '',
      typeLabel: json[typeKey] ?? '',
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      netSales: (json['net_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      profitMarginPercentage:
          (json['profit_margin_percentage'] ?? 0).toDouble(),
      roiPercentage: (json['roi_percentage'] ?? 0).toDouble(),
    );
  }
}

class FiltersApplied {
  final String period;
  final String startDate;
  final String endDate;
  final int? outletId;
  final int? promotionId;
  final int? categoryId;

  FiltersApplied({
    required this.period,
    required this.startDate,
    required this.endDate,
    this.outletId,
    this.promotionId,
    this.categoryId,
  });

  factory FiltersApplied.fromJson(Map<String, dynamic> json) {
    return FiltersApplied(
      period: json['period'] ?? 'custom',
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      outletId: json['outlet_id'],
      promotionId: json['promotion_id'],
      categoryId: json['category_id'],
    );
  }
}
