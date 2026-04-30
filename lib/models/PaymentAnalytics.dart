// Payment Method Analytics Models

class PaymentAnalyticsResponse {
  final bool success;
  final PaymentAnalyticsData data;

  PaymentAnalyticsResponse({required this.success, required this.data});

  factory PaymentAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    return PaymentAnalyticsResponse(
      success: json['success'] ?? false,
      data: PaymentAnalyticsData.fromJson(json['data'] ?? {}),
    );
  }
}

class PaymentAnalyticsData {
  final PaymentStatistics statistics;
  final List<PaymentDistribution> distribution;
  final List<PaymentTrend> trends;
  final List<OutletPaymentBreakdown> outletBreakdown;
  final List<HourlyPaymentAnalysis> hourlyAnalysis;
  final List<PeakHourData> peakHours;
  final List<SuccessRateData> successRates;
  final DateRangeData dateRange;

  PaymentAnalyticsData({
    required this.statistics,
    required this.distribution,
    required this.trends,
    required this.outletBreakdown,
    required this.hourlyAnalysis,
    required this.peakHours,
    required this.successRates,
    required this.dateRange,
  });

  factory PaymentAnalyticsData.fromJson(Map<String, dynamic> json) {
    return PaymentAnalyticsData(
      statistics: PaymentStatistics.fromJson(json['statistics'] ?? {}),
      distribution:
          (json['distribution'] as List?)
              ?.map((e) => PaymentDistribution.fromJson(e))
              .toList() ??
          [],
      trends:
          (json['trends'] as List?)
              ?.map((e) => PaymentTrend.fromJson(e))
              .toList() ??
          [],
      outletBreakdown:
          (json['outlet_breakdown'] as List?)
              ?.map((e) => OutletPaymentBreakdown.fromJson(e))
              .toList() ??
          [],
      hourlyAnalysis:
          (json['hourly_analysis'] as List?)
              ?.map((e) => HourlyPaymentAnalysis.fromJson(e))
              .toList() ??
          [],
      peakHours:
          (json['peak_hours'] as List?)
              ?.map((e) => PeakHourData.fromJson(e))
              .toList() ??
          [],
      successRates:
          (json['success_rates'] as List?)
              ?.map((e) => SuccessRateData.fromJson(e))
              .toList() ??
          [],
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
    );
  }
}

class PaymentStatistics {
  final int totalTransactions;
  final double totalSales;
  final double avgTransaction;
  final double totalProfit;

  PaymentStatistics({
    required this.totalTransactions,
    required this.totalSales,
    required this.avgTransaction,
    required this.totalProfit,
  });

  factory PaymentStatistics.fromJson(Map<String, dynamic> json) {
    return PaymentStatistics(
      totalTransactions: json['total_transactions'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      avgTransaction: (json['avg_transaction'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
    );
  }
}

class PaymentDistribution {
  final String paymentMethod;
  final int transactionCount;
  final double totalSales;
  final double percentage;

  PaymentDistribution({
    required this.paymentMethod,
    required this.transactionCount,
    required this.totalSales,
    required this.percentage,
  });

  factory PaymentDistribution.fromJson(Map<String, dynamic> json) {
    return PaymentDistribution(
      paymentMethod: json['payment_method'] ?? '',
      transactionCount: json['transaction_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }
}

class PaymentTrend {
  final String paymentMethod;
  final List<TrendDataPoint> data;

  PaymentTrend({required this.paymentMethod, required this.data});

  factory PaymentTrend.fromJson(Map<String, dynamic> json) {
    return PaymentTrend(
      paymentMethod: json['payment_method'] ?? '',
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

class OutletPaymentBreakdown {
  final String outletName;
  final List<PaymentMethodData> methods;

  OutletPaymentBreakdown({required this.outletName, required this.methods});

  factory OutletPaymentBreakdown.fromJson(Map<String, dynamic> json) {
    return OutletPaymentBreakdown(
      outletName: json['outlet_name'] ?? '',
      methods:
          (json['methods'] as List?)
              ?.map((e) => PaymentMethodData.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class PaymentMethodData {
  final String paymentMethod;
  final int transactionCount;
  final double totalSales;

  PaymentMethodData({
    required this.paymentMethod,
    required this.transactionCount,
    required this.totalSales,
  });

  factory PaymentMethodData.fromJson(Map<String, dynamic> json) {
    return PaymentMethodData(
      paymentMethod: json['payment_method'] ?? '',
      transactionCount: json['transaction_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
    );
  }
}

class HourlyPaymentAnalysis {
  final String paymentMethod;
  final List<HourlyData> hourlyData;

  HourlyPaymentAnalysis({
    required this.paymentMethod,
    required this.hourlyData,
  });

  factory HourlyPaymentAnalysis.fromJson(Map<String, dynamic> json) {
    return HourlyPaymentAnalysis(
      paymentMethod: json['payment_method'] ?? '',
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
  final double avgTransaction;

  HourlyData({
    required this.hour,
    required this.transactionCount,
    required this.totalSales,
    required this.avgTransaction,
  });

  factory HourlyData.fromJson(Map<String, dynamic> json) {
    return HourlyData(
      hour: json['hour'] ?? 0,
      transactionCount: json['transaction_count'] ?? 0,
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      avgTransaction: (json['avg_transaction'] ?? 0).toDouble(),
    );
  }
}

class PeakHourData {
  final String paymentMethod;
  final int peakHour;
  final int peakTransactions;
  final double peakSales;

  PeakHourData({
    required this.paymentMethod,
    required this.peakHour,
    required this.peakTransactions,
    required this.peakSales,
  });

  factory PeakHourData.fromJson(Map<String, dynamic> json) {
    return PeakHourData(
      paymentMethod: json['payment_method'] ?? '',
      peakHour: json['peak_hour'] ?? 0,
      peakTransactions: json['peak_transactions'] ?? 0,
      peakSales: (json['peak_sales'] ?? 0).toDouble(),
    );
  }
}

class SuccessRateData {
  final String paymentMethod;
  final int completedCount;
  final int failedCount;
  final int totalCount;
  final double successRate;

  SuccessRateData({
    required this.paymentMethod,
    required this.completedCount,
    required this.failedCount,
    required this.totalCount,
    required this.successRate,
  });

  factory SuccessRateData.fromJson(Map<String, dynamic> json) {
    return SuccessRateData(
      paymentMethod: json['payment_method'] ?? '',
      completedCount: json['completed_count'] ?? 0,
      failedCount: json['failed_count'] ?? 0,
      totalCount: json['total_count'] ?? 0,
      successRate: (json['success_rate'] ?? 0).toDouble(),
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
