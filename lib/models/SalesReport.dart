import 'package:pos/models/OpenNota.dart';
import 'package:pos/models/Refund.dart';
import 'package:pos/models/TransactionSummary.dart';

class DashboardData {
  final SalesSummary summary;
  final List<PaymentMethodSales> paymentBreakdown;
  final List<TopProduct> topProducts;
  final List<HourlySales> hourlyTrend;

  DashboardData({
    required this.summary,
    required this.paymentBreakdown,
    required this.topProducts,
    required this.hourlyTrend,
  });

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      summary: SalesSummary.fromJson(json['summary']),
      paymentBreakdown:
          (json['payment_breakdown'] as List)
              .map((e) => PaymentMethodSales.fromJson(e))
              .toList(),
      topProducts:
          (json['top_products'] as List)
              .map((e) => TopProduct.fromJson(e))
              .toList(),
      hourlyTrend:
          (json['hourly_trend'] as List)
              .map((e) => HourlySales.fromJson(e))
              .toList(),
    );
  }
}

// Sales Summary Model
class SalesSummary {
  final PeriodData currentPeriod;
  final PeriodData previousPeriod;
  final GrowthData growth;
  final PeriodInfo period;

  SalesSummary({
    required this.currentPeriod,
    required this.previousPeriod,
    required this.growth,
    required this.period,
  });

  factory SalesSummary.fromJson(Map<String, dynamic> json) {
    return SalesSummary(
      currentPeriod: PeriodData.fromJson(json['current_period']),
      previousPeriod: PeriodData.fromJson(json['previous_period']),
      growth: GrowthData.fromJson(json['growth']),
      period: PeriodInfo.fromJson(json['period']),
    );
  }
}

class PeriodData {
  final double totalSales;
  final double totalCost;
  final double totalProfit;
  final int totalTransactions;
  final double totalDiscount;
  final double totalTax;
  final double avgTransactionValue;
  final double profitMargin;

  PeriodData({
    required this.totalSales,
    required this.totalCost,
    required this.totalProfit,
    required this.totalTransactions,
    required this.totalDiscount,
    required this.totalTax,
    required this.avgTransactionValue,
    required this.profitMargin,
  });

  factory PeriodData.fromJson(Map<String, dynamic> json) {
    return PeriodData(
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalTransactions: json['total_transactions'] ?? 0,
      totalDiscount: (json['total_discount'] ?? 0).toDouble(),
      totalTax: (json['total_tax'] ?? 0).toDouble(),
      avgTransactionValue: (json['avg_transaction_value'] ?? 0).toDouble(),
      profitMargin: (json['profit_margin'] ?? 0).toDouble(),
    );
  }
}

class GrowthData {
  final double salesGrowth;
  final double transactionGrowth;

  GrowthData({required this.salesGrowth, required this.transactionGrowth});

  factory GrowthData.fromJson(Map<String, dynamic> json) {
    return GrowthData(
      salesGrowth: (json['sales_growth'] ?? 0).toDouble(),
      transactionGrowth: (json['transaction_growth'] ?? 0).toDouble(),
    );
  }
}

class PeriodInfo {
  final String startDate;
  final String endDate;

  PeriodInfo({required this.startDate, required this.endDate});

  factory PeriodInfo.fromJson(Map<String, dynamic> json) {
    return PeriodInfo(startDate: json['start_date'], endDate: json['end_date']);
  }
}

// Daily Sales Model
class DailySales {
  final String date;
  final double totalSales;
  final double totalCost;
  final double totalProfit;
  final int totalTransactions;
  final double avgTransactionValue;
  final double profitMargin;

  DailySales({
    required this.date,
    required this.totalSales,
    required this.totalCost,
    required this.totalProfit,
    required this.totalTransactions,
    required this.avgTransactionValue,
    required this.profitMargin,
  });

  factory DailySales.fromJson(Map<String, dynamic> json) {
    return DailySales(
      date: json['date'],
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalTransactions: json['total_transactions'] ?? 0,
      avgTransactionValue: (json['avg_transaction_value'] ?? 0).toDouble(),
      profitMargin: (json['profit_margin'] ?? 0).toDouble(),
    );
  }
}

// Hourly Sales Model
class HourlySales {
  final int hour;
  final String timeLabel;
  final double totalSales;
  final double totalProfit;
  final int totalTransactions;

  HourlySales({
    required this.hour,
    required this.timeLabel,
    required this.totalSales,
    required this.totalProfit,
    required this.totalTransactions,
  });

  factory HourlySales.fromJson(Map<String, dynamic> json) {
    return HourlySales(
      hour: json['hour'],
      timeLabel: json['time_label'],
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalTransactions: json['total_transactions'] ?? 0,
    );
  }
}

// Payment Method Sales Model
class PaymentMethodSales {
  final String paymentMethod;
  final String paymentLabel;
  final double totalSales;
  final double totalProfit;
  final int totalTransactions;
  final double percentage;

  PaymentMethodSales({
    required this.paymentMethod,
    required this.paymentLabel,
    required this.totalSales,
    required this.totalProfit,
    required this.totalTransactions,
    required this.percentage,
  });

  factory PaymentMethodSales.fromJson(Map<String, dynamic> json) {
    return PaymentMethodSales(
      paymentMethod: json['payment_method'],
      paymentLabel: json['payment_label'],
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalTransactions: json['total_transactions'] ?? 0,
      percentage: (json['percentage'] ?? 0).toDouble(),
    );
  }
}

// Category Sales Model
class CategorySales {
  final int categoryId;
  final String categoryName;
  final double totalSales;
  final double totalCost;
  final double totalProfit;
  final double totalQuantity;
  final int totalTransactions;
  final double profitMargin;

  CategorySales({
    required this.categoryId,
    required this.categoryName,
    required this.totalSales,
    required this.totalCost,
    required this.totalProfit,
    required this.totalQuantity,
    required this.totalTransactions,
    required this.profitMargin,
  });

  factory CategorySales.fromJson(Map<String, dynamic> json) {
    return CategorySales(
      categoryId: json['category_id'],
      categoryName: json['category_name'],
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalTransactions: json['total_transactions'] ?? 0,
      profitMargin: (json['profit_margin'] ?? 0).toDouble(),
    );
  }
}

// Cashier Sales Model
class CashierSales {
  final int userId;
  final String cashierName;
  final double totalSales;
  final double totalProfit;
  final int totalTransactions;
  final double avgTransactionValue;

  CashierSales({
    required this.userId,
    required this.cashierName,
    required this.totalSales,
    required this.totalProfit,
    required this.totalTransactions,
    required this.avgTransactionValue,
  });

  factory CashierSales.fromJson(Map<String, dynamic> json) {
    return CashierSales(
      userId: json['user_id'],
      cashierName: json['cashier_name'],
      totalSales: (json['total_sales'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      totalTransactions: json['total_transactions'] ?? 0,
      avgTransactionValue: (json['avg_transaction_value'] ?? 0).toDouble(),
    );
  }
}

// Top Product Model
class TopProduct {
  final int productId;
  final String productName;
  final String? productCode;
  final String? variantName;
  final double totalQuantity;
  final double totalRevenue;
  final double totalCost;
  final double totalProfit;
  final int transactionCount;
  final double profitMargin;

  TopProduct({
    required this.productId,
    required this.productName,
    this.productCode,
    this.variantName,
    required this.totalQuantity,
    required this.totalRevenue,
    required this.totalCost,
    required this.totalProfit,
    required this.transactionCount,
    required this.profitMargin,
  });

  factory TopProduct.fromJson(Map<String, dynamic> json) {
    return TopProduct(
      productId: json['product_id'],
      productName: json['product_name'],
      productCode: json['product_code'],
      variantName: json['variant_name'],
      totalQuantity: (json['total_quantity'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      totalProfit: (json['total_profit'] ?? 0).toDouble(),
      transactionCount: json['transaction_count'] ?? 0,
      profitMargin: (json['profit_margin'] ?? 0).toDouble(),
    );
  }
}

// Slow Moving Product Model
class SlowMovingProduct {
  final int productId;
  final String productName;
  final String? productCode;
  final double totalSold;
  final int currentStock;
  final int daysSinceLastSale;
  final String? lastSaleDate;

  SlowMovingProduct({
    required this.productId,
    required this.productName,
    this.productCode,
    required this.totalSold,
    required this.currentStock,
    required this.daysSinceLastSale,
    this.lastSaleDate,
  });

  factory SlowMovingProduct.fromJson(Map<String, dynamic> json) {
    return SlowMovingProduct(
      productId: json['product_id'],
      productName: json['product_name'],
      productCode: json['product_code'],
      totalSold: (json['total_sold'] ?? 0).toDouble(),
      currentStock: json['current_stock'] ?? 0,
      daysSinceLastSale: json['days_since_last_sale'] ?? 0,
      lastSaleDate: json['last_sale_date'],
    );
  }
}

// Transaction List Response
class TransactionListResponse {
  final List<TransactionItem> data;
  final PaginationInfo pagination;
  final TransactionSummary? summary;

  TransactionListResponse({
    required this.data,
    required this.pagination,
    this.summary,
  });

  factory TransactionListResponse.fromJson(Map<String, dynamic> json) {
    return TransactionListResponse(
      data:
          (json['data'] as List<dynamic>?)
              ?.map((e) => TransactionItem.fromJson(e))
              .toList() ??
          [],
      pagination: PaginationInfo.fromJson(json['pagination'] ?? {}),
      summary:
          json['summary'] != null
              ? TransactionSummary.fromJson(json['summary'])
              : null,
    );
  }
}

class TransactionItem {
  final int id;
  final String transactionCode;
  final String cashierName;
  final double totalAmount;
  final double grossProfit;
  final String paymentMethod;
  final String status;
  final DateTime createdAt;

  TransactionItem({
    required this.id,
    required this.transactionCode,
    required this.cashierName,
    required this.totalAmount,
    required this.grossProfit,
    required this.paymentMethod,
    required this.status,
    required this.createdAt,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    try {
      return TransactionItem(
        id: json['id'],
        transactionCode: json['transaction_code'],
        cashierName: json['cashier_name'],
        // Memastikan konversi ke double aman, menangani null/tipe yang tidak diharapkan
        // Menggunakan num agar bisa menangani int atau double
        totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
        grossProfit: (json['gross_profit'] as num?)?.toDouble() ?? 0.0,
        paymentMethod: json['payment_method'],
        status: json['status'],
        // DateTime.parse bisa melempar FormatException jika string tidak valid atau TypeError jika bukan string
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
      );
    } catch (e, s) {
      // e adalah objek exception (kesalahan)
      // s adalah StackTrace
      print('🚨 ERROR saat parsing TransactionItem: $e');
      print('Stack Trace: $s');
      // Bergantung pada kebutuhan aplikasi:
      // 1. Melemparkan kembali exception agar ditangani di atasnya, ATAU
      // 2. Mengembalikan nilai default/null/dummy jika parsing gagal

      // Contoh 1: Melemparkan kembali exception
      rethrow;

      // Contoh 2: Mengembalikan objek default (jika diperlukan)
      // throw FormatException('Gagal mem-parsing TransactionItem dari JSON: $json. Kesalahan: $e');
    }
  }
}

class PaginationInfo {
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;

  PaginationInfo({
    required this.total,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
  });

  factory PaginationInfo.fromJson(Map<String, dynamic> json) {
    try {
      return PaginationInfo(
        total: json['total'] ?? 0,
        perPage: int.parse(json['per_page'] ?? 0),
        currentPage: int.parse(json['current_page'] ?? 0),
        lastPage: json['last_page'] ?? 0,
      );
    } catch (e, stacktrace) {
      print(e);
      print(stacktrace);
      throw FormatException('Parsing Error in PaginationInfo: $e');
    }
  }
}

// Transaction Detail Model
class TransactionDetail {
  final int id;
  final String transactionCode;
  final String cashierName;
  final String? orderType;
  final int? queueNumber;
  final double subtotal;
  final double discount;
  final double tax;
  final double totalAmount;
  final double totalCost;
  final double grossProfit;
  final double profitMargin;
  final String paymentMethod;
  final double amountPaid;
  final double changeAmount;
  final String status;
  final double totalRefundAmount;
  final String? notes;
  final DateTime createdAt;
  final List<TransactionDetailItem> items;

  final List<Refund>? refund;
  final List<OpenNotaPayment>? openNotaPayments;

  TransactionDetail({
    required this.id,
    required this.transactionCode,
    required this.cashierName,
    this.orderType,
    this.queueNumber,
    required this.subtotal,
    required this.discount,
    required this.tax,
    required this.totalAmount,
    required this.totalCost,
    required this.grossProfit,
    required this.profitMargin,
    required this.paymentMethod,
    required this.amountPaid,
    required this.changeAmount,
    required this.status,
    required this.totalRefundAmount,
    this.notes,
    required this.createdAt,
    required this.items,

    this.refund,
    this.openNotaPayments,
  });

  factory TransactionDetail.fromJson(Map<String, dynamic> json) {
    print('openn : ${json['open_nota_payments']}');
    try {
      return TransactionDetail(
        id: json['id'],
        transactionCode: json['transaction_code'],
        cashierName: json['cashier_name'],
        orderType: json['order_type'],
        queueNumber: json['queue_number'],
        subtotal: (json['subtotal'] ?? 0).toDouble(),
        discount: (json['discount'] ?? 0).toDouble(),
        tax: (json['tax'] ?? json['tax_amount'] ?? 0).toDouble(),
        totalAmount: (json['total_amount'] ?? 0).toDouble(),
        totalCost: (json['total_cost'] ?? 0).toDouble(),
        grossProfit: (json['gross_profit'] ?? 0).toDouble(),
        profitMargin: (json['profit_margin'] ?? 0).toDouble(),
        paymentMethod: json['payment_method'],
        amountPaid: (json['amount_paid'] ?? 0).toDouble(),
        changeAmount: (json['change_amount'] ?? 0).toDouble(),
        status: json['status'],
        totalRefundAmount: (json['total_refund_amount'] ?? 0.0).toDouble(),
        notes: json['notes'],
        createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
        items:
            (json['items'] as List)
                .map((e) => TransactionDetailItem.fromJson(e))
                .toList(),

        refund:
            (json['refunds'] != null)
                ? (json['refunds'] as List)
                    .map(
                      (i) => Refund.fromJson(i),
                    ) // Mapping setiap item di list
                    .toList()
                : [],
        openNotaPayments:
            (json['open_nota_payments'] is List)
                ? (json['open_nota_payments'] as List)
                    .map((i) => OpenNotaPayment.fromJson(i))
                    .toList()
                : [],
      );
    } catch (e, stackTrace) {
      print(e);
      print('stack trace : $stackTrace');
      rethrow;
    }
  }
}

class TransactionDetailItem {
  final String productName;
  final String? variantName;
  final String? sku;
  final double quantity;
  final String unitOfMeasure;
  final double sellingPrice;
  final double costPrice;
  final double subtotal;
  final double discountAmount;
  final double promoDiscountAmount;
  final List<RefundItem>? refundItems;

  TransactionDetailItem({
    required this.productName,
    this.variantName,
    this.sku,
    required this.quantity,
    required this.unitOfMeasure,
    required this.sellingPrice,
    required this.costPrice,
    required this.subtotal,
    required this.discountAmount,
    required this.promoDiscountAmount,
    this.refundItems,
  });

  factory TransactionDetailItem.fromJson(Map<String, dynamic> json) {
    return TransactionDetailItem(
      productName: json['product_name'],
      variantName: json['variant_name'],
      sku: json['sku'],
      quantity: (json['quantity'] ?? 0).toDouble(),
      unitOfMeasure: json['unit_of_measure'],
      sellingPrice: (json['selling_price'] ?? 0).toDouble(),
      costPrice: (json['cost_price'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      discountAmount: (json['discount_amount'] ?? 0).toDouble(),
      promoDiscountAmount: (json['promo_discount_amount'] ?? 0).toDouble(),
      refundItems:
          json['refund_items'] != null
              ? (json['refund_items'] as List)
                  .map((i) => RefundItem.fromJson(i))
                  .toList()
              : [], // Kembalikan list kosong jika null
    );
  }
}

// Target Comparison Model
class TargetComparison {
  final TargetPeriod period;
  final TargetData target;
  final ActualData actual;
  final AchievementData achievement;

  TargetComparison({
    required this.period,
    required this.target,
    required this.actual,
    required this.achievement,
  });

  factory TargetComparison.fromJson(Map<String, dynamic> json) {
    return TargetComparison(
      period: TargetPeriod.fromJson(json['period']),
      target: TargetData.fromJson(json['target']),
      actual: ActualData.fromJson(json['actual']),
      achievement: AchievementData.fromJson(json['achievement']),
    );
  }
}

class TargetPeriod {
  final int year;
  final int month;
  final String monthName;

  TargetPeriod({
    required this.year,
    required this.month,
    required this.monthName,
  });

  factory TargetPeriod.fromJson(Map<String, dynamic> json) {
    return TargetPeriod(
      year: json['year'],
      month: json['month'],
      monthName: json['month_name'],
    );
  }
}

class TargetData {
  final double sales;
  final int transactions;
  final double profit;
  final bool hasTarget;

  TargetData({
    required this.sales,
    required this.transactions,
    required this.profit,
    required this.hasTarget,
  });

  factory TargetData.fromJson(Map<String, dynamic> json) {
    return TargetData(
      sales: (json['sales'] ?? 0).toDouble(),
      transactions: json['transactions'] ?? 0,
      profit: (json['profit'] ?? 0).toDouble(),
      hasTarget: json['has_target'] ?? false,
    );
  }
}

class ActualData {
  final double sales;
  final int transactions;
  final double profit;

  ActualData({
    required this.sales,
    required this.transactions,
    required this.profit,
  });

  factory ActualData.fromJson(Map<String, dynamic> json) {
    return ActualData(
      sales: (json['sales'] ?? 0).toDouble(),
      transactions: json['transactions'] ?? 0,
      profit: (json['profit'] ?? 0).toDouble(),
    );
  }
}

class AchievementData {
  final double salesPercentage;
  final double transactionPercentage;
  final double profitPercentage;
  final String status;

  AchievementData({
    required this.salesPercentage,
    required this.transactionPercentage,
    required this.profitPercentage,
    required this.status,
  });

  factory AchievementData.fromJson(Map<String, dynamic> json) {
    return AchievementData(
      salesPercentage: (json['sales_percentage'] ?? 0).toDouble(),
      transactionPercentage: (json['transaction_percentage'] ?? 0).toDouble(),
      profitPercentage: (json['profit_percentage'] ?? 0).toDouble(),
      status: json['status'] ?? 'not_achieved',
    );
  }
}
