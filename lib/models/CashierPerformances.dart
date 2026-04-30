// Cashier Performance Models

class CashierPerformanceResponse {
  final bool success;
  final CashierPerformanceData data;

  CashierPerformanceResponse({required this.success, required this.data});

  factory CashierPerformanceResponse.fromJson(Map<String, dynamic> json) {
    return CashierPerformanceResponse(
      success: json['success'] ?? false,
      data: CashierPerformanceData.fromJson(json['data'] ?? {}),
    );
  }
}

class CashierPerformanceData {
  final CashierStatistics statistics;
  final List<CashierComparison> comparison;
  final List<CashierTrend> trends;
  final List<CashierContribution> contribution;
  final List<PaymentMethodBreakdown> paymentBreakdown;
  final List<HourlyProductivity> hourlyProductivity;
  final DateRangeData dateRange;

  CashierPerformanceData({
    required this.statistics,
    required this.comparison,
    required this.trends,
    required this.contribution,
    required this.paymentBreakdown,
    required this.hourlyProductivity,
    required this.dateRange,
  });

  factory CashierPerformanceData.fromJson(Map<String, dynamic> json) {
    return CashierPerformanceData(
      statistics: CashierStatistics.fromJson(json['statistics'] ?? {}),
      comparison:
          (json['comparison'] as List?)
              ?.map((e) => CashierComparison.fromJson(e))
              .toList() ??
          [],
      trends:
          (json['trends'] as List?)
              ?.map((e) => CashierTrend.fromJson(e))
              .toList() ??
          [],
      contribution:
          (json['contribution'] as List?)
              ?.map((e) => CashierContribution.fromJson(e))
              .toList() ??
          [],
      paymentBreakdown:
          (json['payment_breakdown'] as List?)
              ?.map((e) => PaymentMethodBreakdown.fromJson(e))
              .toList() ??
          [],
      hourlyProductivity:
          (json['hourly_productivity'] as List?)
              ?.map((e) => HourlyProductivity.fromJson(e))
              .toList() ??
          [],
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
    );
  }
}

class CashierStatistics {
  final int totalTransactions;
  final double totalSales;
  final double avgTransaction;
  final double totalProfit;
  final int totalCashiers;
  final double cancellationRate;

  CashierStatistics({
    required this.totalTransactions,
    required this.totalSales,
    required this.avgTransaction,
    required this.totalProfit,
    required this.totalCashiers,
    required this.cancellationRate,
  });

  factory CashierStatistics.fromJson(Map<String, dynamic> json) {
    return CashierStatistics(
      totalTransactions: json['total_transactions'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      avgTransaction: (json['avg_transaction'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalCashiers: json['total_cashiers'] ?? 0,
      cancellationRate: (json['cancellation_rate'] ?? 0).toDouble(),
    );
  }
}

class CashierComparison {
  final int cashierId;
  final String cashierName;
  final int transactionCount;
  final double totalSales;
  final double grossProfit;
  final double avgTransaction;

  CashierComparison({
    required this.cashierId,
    required this.cashierName,
    required this.transactionCount,
    required this.totalSales,
    required this.grossProfit,
    required this.avgTransaction,
  });

  factory CashierComparison.fromJson(Map<String, dynamic> json) {
    return CashierComparison(
      cashierId: json['cashier_id'] ?? 0,
      cashierName: json['cashier_name'] ?? '',
      transactionCount: json['transaction_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      grossProfit: (json['gross_profit'] ?? 0).toDouble(),
      avgTransaction: (json['avg_transaction'] ?? 0).toDouble(),
    );
  }
}

class CashierTrend {
  final int cashierId;
  final String cashierName;
  final List<TrendDataPoint> data;

  CashierTrend({
    required this.cashierId,
    required this.cashierName,
    required this.data,
  });

  factory CashierTrend.fromJson(Map<String, dynamic> json) {
    return CashierTrend(
      cashierId: json['cashier_id'] ?? 0,
      cashierName: json['cashier_name'] ?? '',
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
  final double totalSales;
  final int transactionCount;

  TrendDataPoint({
    required this.period,
    required this.totalSales,
    required this.transactionCount,
  });

  factory TrendDataPoint.fromJson(Map<String, dynamic> json) {
    return TrendDataPoint(
      period: json['period'] ?? '',
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      transactionCount: json['transaction_count'] ?? 0,
    );
  }
}

class CashierContribution {
  final int cashierId;
  final String cashierName;
  final double totalSales;
  final double percentage;

  CashierContribution({
    required this.cashierId,
    required this.cashierName,
    required this.totalSales,
    required this.percentage,
  });

  factory CashierContribution.fromJson(Map<String, dynamic> json) {
    return CashierContribution(
      cashierId: json['cashier_id'] ?? 0,
      cashierName: json['cashier_name'] ?? '',
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }
}

class PaymentMethodBreakdown {
  final String cashierName;
  final List<PaymentMethod> methods;

  PaymentMethodBreakdown({required this.cashierName, required this.methods});

  factory PaymentMethodBreakdown.fromJson(Map<String, dynamic> json) {
    return PaymentMethodBreakdown(
      cashierName: json['cashier_name'] ?? '',
      methods:
          (json['methods'] as List?)
              ?.map((e) => PaymentMethod.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PaymentMethod {
  final String paymentMethod;
  final int transactionCount;
  final double totalSales;

  PaymentMethod({
    required this.paymentMethod,
    required this.transactionCount,
    required this.totalSales,
  });

  factory PaymentMethod.fromJson(Map<String, dynamic> json) {
    return PaymentMethod(
      paymentMethod: json['payment_method'] ?? '',
      transactionCount: json['transaction_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
    );
  }
}

class HourlyProductivity {
  final String cashierName;
  final List<HourlyData> hourlyData;

  HourlyProductivity({required this.cashierName, required this.hourlyData});

  factory HourlyProductivity.fromJson(Map<String, dynamic> json) {
    return HourlyProductivity(
      cashierName: json['cashier_name'] ?? '',
      hourlyData:
          (json['hourly_data'] as List?)
              ?.map((e) => HourlyData.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class HourlyData {
  final int hour;
  final int transactionCount;
  final double totalSales;
  final double avgPerTransaction;

  HourlyData({
    required this.hour,
    required this.transactionCount,
    required this.totalSales,
    required this.avgPerTransaction,
  });

  factory HourlyData.fromJson(Map<String, dynamic> json) {
    return HourlyData(
      hour: json['hour'] ?? 0,
      transactionCount: json['transaction_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      avgPerTransaction: (json['avg_per_transaction'] ?? 0).toDouble(),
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
