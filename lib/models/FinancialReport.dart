// Financial Summary Model
class FinancialSummary {
  final RevenueData revenue;
  final ExpenseData expenses;
  final ProfitData profit;
  final CashFlowSummary cashFlow;
  final PeriodInfo period;

  FinancialSummary({
    required this.revenue,
    required this.expenses,
    required this.profit,
    required this.cashFlow,
    required this.period,
  });

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    return FinancialSummary(
      revenue: RevenueData.fromJson(json['revenue']),
      expenses: ExpenseData.fromJson(json['expenses']),
      profit: ProfitData.fromJson(json['profit']),
      cashFlow: CashFlowSummary.fromJson(json['cash_flow']),
      period: PeriodInfo.fromJson(json['period']),
    );
  }
}

class RevenueData {
  final double totalRevenue;
  final double totalCost;
  final double grossProfit;

  RevenueData({
    required this.totalRevenue,
    required this.totalCost,
    required this.grossProfit,
  });

  factory RevenueData.fromJson(Map<String, dynamic> json) {
    return RevenueData(
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalCost: (json['total_cost'] ?? 0).toDouble(),
      grossProfit: (json['gross_profit'] ?? 0).toDouble(),
    );
  }
}

class ExpenseData {
  final double totalExpenses;

  ExpenseData({required this.totalExpenses});

  factory ExpenseData.fromJson(Map<String, dynamic> json) {
    return ExpenseData(totalExpenses: (json['total_expenses'] ?? 0).toDouble());
  }
}

class ProfitData {
  final double netProfit;
  final double netProfitMargin;

  ProfitData({required this.netProfit, required this.netProfitMargin});

  factory ProfitData.fromJson(Map<String, dynamic> json) {
    return ProfitData(
      netProfit: (json['net_profit'] ?? 0).toDouble(),
      netProfitMargin: (json['net_profit_margin'] ?? 0).toDouble(),
    );
  }
}

class CashFlowSummary {
  final double totalCashIn;
  final double totalCashOut;
  final double netCashFlow;

  CashFlowSummary({
    required this.totalCashIn,
    required this.totalCashOut,
    required this.netCashFlow,
  });

  factory CashFlowSummary.fromJson(Map<String, dynamic> json) {
    return CashFlowSummary(
      totalCashIn: (json['total_cash_in'] ?? 0).toDouble(),
      totalCashOut: (json['total_cash_out'] ?? 0).toDouble(),
      netCashFlow: (json['net_cash_flow'] ?? 0).toDouble(),
    );
  }
}

class PeriodInfo {
  final DateTime startDate;
  final DateTime endDate;

  PeriodInfo({required this.startDate, required this.endDate});

  factory PeriodInfo.fromJson(Map<String, dynamic> json) {
    return PeriodInfo(
      startDate: DateTime.parse(json['start_date'] as String).toLocal(),
      endDate: DateTime.parse(json['end_date'] as String).toLocal(),
    );
  }
}

// Profit & Loss Model
class ProfitLossStatement {
  final ProfitLossRevenue revenue;
  final double costOfGoodsSold;
  final double grossProfit;
  final double grossProfitMargin;
  final OperatingExpenses operatingExpenses;
  final double netProfit;
  final double netProfitMargin;
  final PeriodInfo period;

  ProfitLossStatement({
    required this.revenue,
    required this.costOfGoodsSold,
    required this.grossProfit,
    required this.grossProfitMargin,
    required this.operatingExpenses,
    required this.netProfit,
    required this.netProfitMargin,
    required this.period,
  });

  factory ProfitLossStatement.fromJson(Map<String, dynamic> json) {
    return ProfitLossStatement(
      revenue: ProfitLossRevenue.fromJson(json['revenue']),
      costOfGoodsSold: (json['cost_of_goods_sold'] ?? 0).toDouble(),
      grossProfit: (json['gross_profit'] ?? 0).toDouble(),
      grossProfitMargin: (json['gross_profit_margin'] ?? 0).toDouble(),
      operatingExpenses: OperatingExpenses.fromJson(json['operating_expenses']),
      netProfit: (json['net_profit'] ?? 0).toDouble(),
      netProfitMargin: (json['net_profit_margin'] ?? 0).toDouble(),
      period: PeriodInfo.fromJson(json['period']),
    );
  }
}

class ProfitLossRevenue {
  final double grossSales;
  final double discount;
  final double netSales;

  ProfitLossRevenue({
    required this.grossSales,
    required this.discount,
    required this.netSales,
  });

  factory ProfitLossRevenue.fromJson(Map<String, dynamic> json) {
    return ProfitLossRevenue(
      grossSales: (json['gross_sales'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      netSales: (json['net_sales'] ?? 0).toDouble(),
    );
  }
}

class OperatingExpenses {
  final List<ExpenseByCategory> byCategory;
  final double total;

  OperatingExpenses({required this.byCategory, required this.total});

  factory OperatingExpenses.fromJson(Map<String, dynamic> json) {
    return OperatingExpenses(
      byCategory:
          (json['by_category'] as List)
              .map((e) => ExpenseByCategory.fromJson(e))
              .toList(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class ExpenseByCategory {
  final String categoryName;
  final String categoryCode;
  final double amount;

  ExpenseByCategory({
    required this.categoryName,
    required this.categoryCode,
    required this.amount,
  });

  factory ExpenseByCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseByCategory(
      categoryName: json['category_name'],
      categoryCode: json['category_code'],
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}

// Cash Flow Model
class CashFlowReport {
  final CashFlowActivities operatingActivities;
  final CashFlowActivities investingActivities;
  final CashFlowActivities financingActivities;
  final CashFlowSummaryDetail summary;
  final PeriodInfo period;

  CashFlowReport({
    required this.operatingActivities,
    required this.investingActivities,
    required this.financingActivities,
    required this.summary,
    required this.period,
  });

  factory CashFlowReport.fromJson(Map<String, dynamic> json) {
    return CashFlowReport(
      operatingActivities: CashFlowActivities.fromJson(
        json['operating_activities'],
      ),
      investingActivities: CashFlowActivities.fromJson(
        json['investing_activities'],
      ),
      financingActivities: CashFlowActivities.fromJson(
        json['financing_activities'],
      ),
      summary: CashFlowSummaryDetail.fromJson(json['summary']),
      period: PeriodInfo.fromJson(json['period']),
    );
  }
}

class CashFlowActivities {
  final double? cashFromSales;
  final double? cashFromQRIS;
  final double? cashFromTransferBank;
  final double? cashFromCredit;
  final double? cashFromOpenNota;
  final double? cashForExpenses;
  final double? qrisForExpenses;
  final double? eWalletForExpenses;
  final double? transferBankForExpenses;
  final double? cashIn;
  final double? cashOut;
  final double netOperatingCashFlow;
  final double? netInvestingCashFlow;
  final double? netFinancingCashFlow;

  CashFlowActivities({
    this.cashFromSales,
    this.cashFromQRIS,
    this.cashFromTransferBank,
    this.cashFromCredit,
    this.cashFromOpenNota,
    this.cashForExpenses,
    this.qrisForExpenses,
    this.eWalletForExpenses,
    this.transferBankForExpenses,
    this.cashIn,
    this.cashOut,
    this.netOperatingCashFlow = 0,
    this.netInvestingCashFlow,
    this.netFinancingCashFlow,
  });

  factory CashFlowActivities.fromJson(Map<String, dynamic> json) {
    return CashFlowActivities(
      cashFromSales: json['cash_from_sales']?.toDouble(),
      cashFromQRIS: json['qris_from_sales']?.toDouble(),
      cashFromTransferBank: json['bank_transfer_from_sales']?.toDouble(),
      cashFromCredit: json['credit_from_sales']?.toDouble(),
      cashFromOpenNota: json['open_nota_from_sales']?.toDouble(),
      cashForExpenses: json['cash_for_expenses']?.toDouble(),
      qrisForExpenses: json['qris_for_expenses']?.toDouble(),
      eWalletForExpenses: json['ewallet_for_expenses']?.toDouble(),
      transferBankForExpenses: json['bank_transfer_for_expenses']?.toDouble(),
      cashIn: json['cash_in']?.toDouble(),
      cashOut: json['cash_out']?.toDouble(),
      netOperatingCashFlow: (json['net_operating_cash_flow'] ?? 0).toDouble(),
      netInvestingCashFlow: json['net_investing_cash_flow']?.toDouble(),
      netFinancingCashFlow: json['net_financing_cash_flow']?.toDouble(),
    );
  }
}

class CashFlowSummaryDetail {
  final double beginningCashBalance;
  final double netCashFlow;
  final double endingCashBalance;

  CashFlowSummaryDetail({
    required this.beginningCashBalance,
    required this.netCashFlow,
    required this.endingCashBalance,
  });

  factory CashFlowSummaryDetail.fromJson(Map<String, dynamic> json) {
    return CashFlowSummaryDetail(
      beginningCashBalance: (json['beginning_cash_balance'] ?? 0).toDouble(),
      netCashFlow: (json['net_cash_flow'] ?? 0).toDouble(),
      endingCashBalance: (json['ending_cash_balance'] ?? 0).toDouble(),
    );
  }
}
