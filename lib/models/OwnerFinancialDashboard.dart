// Financial Dashboard Models

class FinancialDashboardResponse {
  final bool success;
  final FinancialDashboardData data;

  FinancialDashboardResponse({required this.success, required this.data});

  factory FinancialDashboardResponse.fromJson(Map<String, dynamic> json) {
    return FinancialDashboardResponse(
      success: json['success'] ?? false,
      data: FinancialDashboardData.fromJson(json['data'] ?? {}),
    );
  }
}

class FinancialDashboardData {
  final FinancialSummary summary;
  final List<RevenueTrend> revenueTrends;
  final List<ExpenseBreakdown> expenseBreakdown;
  final CashFlowSummary cashFlowSummary;
  final HealthMetrics healthMetrics;
  final DateRangeData dateRange;
  final OutletInfo? outletInfo;

  FinancialDashboardData({
    required this.summary,
    required this.revenueTrends,
    required this.expenseBreakdown,
    required this.cashFlowSummary,
    required this.healthMetrics,
    required this.dateRange,
    required this.outletInfo,
  });

  factory FinancialDashboardData.fromJson(Map<String, dynamic> json) {
    return FinancialDashboardData(
      summary: FinancialSummary.fromJson(json['summary'] ?? {}),
      revenueTrends:
          (json['revenue_trends'] as List?)
              ?.map((e) => RevenueTrend.fromJson(e))
              .toList() ??
          [],
      expenseBreakdown:
          (json['expense_breakdown'] as List?)
              ?.map((e) => ExpenseBreakdown.fromJson(e))
              .toList() ??
          [],
      cashFlowSummary: CashFlowSummary.fromJson(
        json['cash_flow_summary'] ?? {},
      ),
      healthMetrics: HealthMetrics.fromJson(json['health_metrics'] ?? {}),
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
      outletInfo: OutletInfo.fromJson(json['outlet_info']),
    );
  }
}

class FinancialSummary {
  final double totalRevenue;
  final double totalCogs;
  final double grossProfit;
  final double operatingExpenses;
  final double depreciation;
  final double netProfit;
  final double totalAssets;
  final double totalLiabilities;
  final double equity;
  final double cashBalance;
  final double grossProfitMargin;
  final double netProfitMargin;

  FinancialSummary({
    required this.totalRevenue,
    required this.totalCogs,
    required this.grossProfit,
    required this.operatingExpenses,
    required this.depreciation,
    required this.netProfit,
    required this.totalAssets,
    required this.totalLiabilities,
    required this.equity,
    required this.cashBalance,
    required this.grossProfitMargin,
    required this.netProfitMargin,
  });

  factory FinancialSummary.fromJson(Map<String, dynamic> json) {
    return FinancialSummary(
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      totalCogs: (json['total_cogs'] ?? 0).toDouble(),
      grossProfit: (json['gross_profit'] ?? 0).toDouble(),
      operatingExpenses: (json['total_operating_expenses'] ?? 0).toDouble(),
      depreciation: (json['depreciation_expense'] ?? 0).toDouble(),
      netProfit: (json['net_profit'] ?? 0).toDouble(),
      totalAssets: (json['total_assets'] ?? 0).toDouble(),
      totalLiabilities: (json['total_liabilities'] ?? 0).toDouble(),
      equity: (json['total_equity'] ?? 0).toDouble(),
      cashBalance: (json['cash_balance'] ?? 0).toDouble(),
      grossProfitMargin: (json['gross_profit_margin'] ?? 0).toDouble(),
      netProfitMargin: (json['net_profit_margin'] ?? 0).toDouble(),
    );
  }
}

class RevenueTrend {
  final String period;
  final double revenue;
  final double profit;

  RevenueTrend({
    required this.period,
    required this.revenue,
    required this.profit,
  });

  factory RevenueTrend.fromJson(Map<String, dynamic> json) {
    return RevenueTrend(
      period: json['period'] ?? '',
      revenue: (json['revenue'] ?? 0).toDouble(),
      profit: (json['profit'] ?? 0).toDouble(),
    );
  }
}

class ExpenseBreakdown {
  final String category;
  final double amount;

  ExpenseBreakdown({required this.category, required this.amount});

  factory ExpenseBreakdown.fromJson(Map<String, dynamic> json) {
    return ExpenseBreakdown(
      category: json['category'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}

class CashFlowSummary {
  final double operatingCashFlow;
  final double investingCashFlow;
  final double financingCashFlow;
  final double netCashFlow;

  CashFlowSummary({
    required this.operatingCashFlow,
    required this.investingCashFlow,
    required this.financingCashFlow,
    required this.netCashFlow,
  });

  factory CashFlowSummary.fromJson(Map<String, dynamic> json) {
    return CashFlowSummary(
      operatingCashFlow: (json['operating_cash_flow'] ?? 0).toDouble(),
      investingCashFlow: (json['investing_cash_flow'] ?? 0).toDouble(),
      financingCashFlow: (json['financing_cash_flow'] ?? 0).toDouble(),
      netCashFlow: (json['net_cash_flow'] ?? 0).toDouble(),
    );
  }
}

class HealthMetrics {
  final double currentRatio;
  final double quickRatio;
  final double debtToEquityRatio;
  final double returnOnAssets;
  final double returnOnEquity;
  final double healthScore;
  final String healthStatus;

  HealthMetrics({
    required this.currentRatio,
    required this.quickRatio,
    required this.debtToEquityRatio,
    required this.returnOnAssets,
    required this.returnOnEquity,
    required this.healthScore,
    required this.healthStatus,
  });

  factory HealthMetrics.fromJson(Map<String, dynamic> json) {
    return HealthMetrics(
      currentRatio: (json['current_ratio'] ?? 0).toDouble(),
      quickRatio: (json['quick_ratio'] ?? 0).toDouble(),
      debtToEquityRatio: (json['debt_to_equity_ratio'] ?? 0).toDouble(),
      returnOnAssets: (json['return_on_assets'] ?? 0).toDouble(),
      returnOnEquity: (json['return_on_equity'] ?? 0).toDouble(),
      healthScore: (json['health_score'] ?? 0).toDouble(),
      healthStatus: json['health_status'] ?? 'unknown',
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

// Profit & Loss Models
class ProfitLossResponse {
  final bool success;
  final ProfitLossData data;

  ProfitLossResponse({required this.success, required this.data});

  factory ProfitLossResponse.fromJson(Map<String, dynamic> json) {
    return ProfitLossResponse(
      success: json['success'] ?? false,
      data: ProfitLossData.fromJson(json['data'] ?? {}),
    );
  }
}

class ProfitLossData {
  final ProfitLossStatement currentPeriod;
  final ProfitLossStatement? previousPeriod;
  final DateRangeData dateRange;

  ProfitLossData({
    required this.currentPeriod,
    this.previousPeriod,
    required this.dateRange,
  });

  factory ProfitLossData.fromJson(Map<String, dynamic> json) {
    return ProfitLossData(
      currentPeriod: ProfitLossStatement.fromJson(json['current_period'] ?? {}),
      previousPeriod:
          json['previous_period'] != null
              ? ProfitLossStatement.fromJson(json['previous_period'])
              : null,
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
    );
  }
}

class ProfitLossStatement {
  final RevenueData revenue;
  final CostOfRevenue costOfRevenue;
  final double grossProfit;
  final double grossProfitMargin;
  final OperatingExpenses operatingExpenses;
  final double operatingProfit;
  final OtherItems otherItems;
  final double profitBeforeTax;
  final double taxExpense;
  final double netProfit;
  final double netProfitMargin;

  ProfitLossStatement({
    required this.revenue,
    required this.costOfRevenue,
    required this.grossProfit,
    required this.grossProfitMargin,
    required this.operatingExpenses,
    required this.operatingProfit,
    required this.otherItems,
    required this.profitBeforeTax,
    required this.taxExpense,
    required this.netProfit,
    required this.netProfitMargin,
  });

  factory ProfitLossStatement.fromJson(Map<String, dynamic> json) {
    return ProfitLossStatement(
      revenue: RevenueData.fromJson(json['revenue'] ?? {}),
      costOfRevenue: CostOfRevenue.fromJson(json['cost_of_revenue'] ?? {}),
      grossProfit: (json['gross_profit'] ?? 0).toDouble(),
      grossProfitMargin: (json['gross_profit_margin'] ?? 0).toDouble(),
      operatingExpenses: OperatingExpenses.fromJson(
        json['operating_expenses'] ?? {},
      ),
      operatingProfit: (json['operating_profit'] ?? 0).toDouble(),
      otherItems: OtherItems.fromJson(json['other_items'] ?? {}),
      profitBeforeTax: (json['profit_before_tax'] ?? 0).toDouble(),
      taxExpense: (json['tax_expense'] ?? 0).toDouble(),
      netProfit: (json['net_profit'] ?? 0).toDouble(),
      netProfitMargin: (json['net_profit_margin'] ?? 0).toDouble(),
    );
  }
}

class RevenueData {
  final double salesRevenue;
  final double otherIncome;
  final double totalRevenue;

  RevenueData({
    required this.salesRevenue,
    required this.otherIncome,
    required this.totalRevenue,
  });

  factory RevenueData.fromJson(Map<String, dynamic> json) {
    return RevenueData(
      salesRevenue: (json['sales_revenue'] ?? 0).toDouble(),
      otherIncome: (json['other_income'] ?? 0).toDouble(),
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
    );
  }
}

class CostOfRevenue {
  final double cogs;

  CostOfRevenue({required this.cogs});

  factory CostOfRevenue.fromJson(Map<String, dynamic> json) {
    return CostOfRevenue(cogs: (json['cogs'] ?? 0).toDouble());
  }
}

class OperatingExpenses {
  final List<ExpenseDetail> details;
  final double total;

  OperatingExpenses({required this.details, required this.total});

  factory OperatingExpenses.fromJson(Map<String, dynamic> json) {
    return OperatingExpenses(
      details:
          (json['details'] as List?)
              ?.map((e) => ExpenseDetail.fromJson(e))
              .toList() ??
          [],
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class ExpenseDetail {
  final String category;
  final double amount;

  ExpenseDetail({required this.category, required this.amount});

  factory ExpenseDetail.fromJson(Map<String, dynamic> json) {
    return ExpenseDetail(
      category: json['category'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
    );
  }
}

class OtherItems {
  final double otherIncome;
  final double interestExpense;

  OtherItems({required this.otherIncome, required this.interestExpense});

  factory OtherItems.fromJson(Map<String, dynamic> json) {
    return OtherItems(
      otherIncome: (json['other_income'] ?? 0).toDouble(),
      interestExpense: (json['interest_expense'] ?? 0).toDouble(),
    );
  }
}

// Cash Flow Models
class CashFlowResponse {
  final bool success;
  final CashFlowData data;

  CashFlowResponse({required this.success, required this.data});

  factory CashFlowResponse.fromJson(Map<String, dynamic> json) {
    return CashFlowResponse(
      success: json['success'] ?? false,
      data: CashFlowData.fromJson(json['data'] ?? {}),
    );
  }
}

class CashFlowData {
  final CashFlowStatement cashFlow;
  final DateRangeData dateRange;

  CashFlowData({required this.cashFlow, required this.dateRange});

  factory CashFlowData.fromJson(Map<String, dynamic> json) {
    return CashFlowData(
      cashFlow: CashFlowStatement.fromJson(json['cash_flow'] ?? {}),
      dateRange: DateRangeData.fromJson(json['date_range'] ?? {}),
    );
  }
}

class CashFlowStatement {
  final OperatingActivities operatingActivities;
  final InvestingActivities investingActivities;
  final FinancingActivities financingActivities;
  final double netCashFlow;
  final double openingCashBalance;
  final double closingCashBalance;

  CashFlowStatement({
    required this.operatingActivities,
    required this.investingActivities,
    required this.financingActivities,
    required this.netCashFlow,
    required this.openingCashBalance,
    required this.closingCashBalance,
  });

  factory CashFlowStatement.fromJson(Map<String, dynamic> json) {
    return CashFlowStatement(
      operatingActivities: OperatingActivities.fromJson(
        json['operating_activities'] ?? {},
      ),
      investingActivities: InvestingActivities.fromJson(
        json['investing_activities'] ?? {},
      ),
      financingActivities: FinancingActivities.fromJson(
        json['financing_activities'] ?? {},
      ),
      netCashFlow: (json['net_cash_flow'] ?? 0).toDouble(),
      openingCashBalance: (json['opening_cash_balance'] ?? 0).toDouble(),
      closingCashBalance: (json['closing_cash_balance'] ?? 0).toDouble(),
    );
  }
}

class OperatingActivities {
  final double cashFromSales;
  final double cashForExpenses;
  final double cashForSalaries;
  final double cashToSuppliers;
  final double netOperatingCash;

  OperatingActivities({
    required this.cashFromSales,
    required this.cashForExpenses,
    required this.cashForSalaries,
    required this.cashToSuppliers,
    required this.netOperatingCash,
  });

  factory OperatingActivities.fromJson(Map<String, dynamic> json) {
    return OperatingActivities(
      cashFromSales: (json['cash_from_sales'] ?? 0).toDouble(),
      cashForExpenses: (json['cash_for_expenses'] ?? 0).toDouble(),
      cashForSalaries: (json['cash_for_salaries'] ?? 0).toDouble(),
      cashToSuppliers: (json['cash_to_suppliers'] ?? 0).toDouble(),
      netOperatingCash: (json['net_operating_cash'] ?? 0).toDouble(),
    );
  }
}

class InvestingActivities {
  final double assetPurchases;
  final double assetSales;
  final double netInvestingCash;

  InvestingActivities({
    required this.assetPurchases,
    required this.assetSales,
    required this.netInvestingCash,
  });

  factory InvestingActivities.fromJson(Map<String, dynamic> json) {
    return InvestingActivities(
      assetPurchases: (json['asset_purchases'] ?? 0).toDouble(),
      assetSales: (json['asset_sales'] ?? 0).toDouble(),
      netInvestingCash: (json['net_investing_cash'] ?? 0).toDouble(),
    );
  }
}

class FinancingActivities {
  final double loanProceeds;
  final double loanPayments;
  final double ownerInvestments;
  final double ownerWithdrawals;
  final double netFinancingCash;

  FinancingActivities({
    required this.loanProceeds,
    required this.loanPayments,
    required this.ownerInvestments,
    required this.ownerWithdrawals,
    required this.netFinancingCash,
  });

  factory FinancingActivities.fromJson(Map<String, dynamic> json) {
    return FinancingActivities(
      loanProceeds: (json['loan_proceeds'] ?? 0).toDouble(),
      loanPayments: (json['loan_payments'] ?? 0).toDouble(),
      ownerInvestments: (json['owner_investments'] ?? 0).toDouble(),
      ownerWithdrawals: (json['owner_withdrawals'] ?? 0).toDouble(),
      netFinancingCash: (json['net_financing_cash'] ?? 0).toDouble(),
    );
  }
}

// Balance Sheet Models
class BalanceSheetResponse {
  final bool success;
  final BalanceSheetData data;

  BalanceSheetResponse({required this.success, required this.data});

  factory BalanceSheetResponse.fromJson(Map<String, dynamic> json) {
    return BalanceSheetResponse(
      success: json['success'] ?? false,
      data: BalanceSheetData.fromJson(json['data'] ?? {}),
    );
  }
}

class BalanceSheetData {
  final BalanceSheet balanceSheet;
  final String asOfDate;

  BalanceSheetData({required this.balanceSheet, required this.asOfDate});

  factory BalanceSheetData.fromJson(Map<String, dynamic> json) {
    return BalanceSheetData(
      balanceSheet: BalanceSheet.fromJson(json['balance_sheet'] ?? {}),
      asOfDate: json['as_of_date'] ?? '',
    );
  }
}

class BalanceSheet {
  final Assets assets;
  final Liabilities liabilities;
  final Equity equity;
  final Totals totals;

  BalanceSheet({
    required this.assets,
    required this.liabilities,
    required this.equity,
    required this.totals,
  });

  factory BalanceSheet.fromJson(Map<String, dynamic> json) {
    return BalanceSheet(
      assets: Assets.fromJson(json['assets'] ?? {}),
      liabilities: Liabilities.fromJson(json['liabilities'] ?? {}),
      equity: Equity.fromJson(json['equity'] ?? {}),
      totals: Totals.fromJson(json['totals'] ?? {}),
    );
  }
}

class Assets {
  final CurrentAssets currentAssets;
  final FixedAssets fixedAssets;

  Assets({required this.currentAssets, required this.fixedAssets});

  factory Assets.fromJson(Map<String, dynamic> json) {
    return Assets(
      currentAssets: CurrentAssets.fromJson(json['current_assets'] ?? {}),
      fixedAssets: FixedAssets.fromJson(json['fixed_assets'] ?? {}),
    );
  }
}

class CurrentAssets {
  final double cashAndEquivalents;
  final double cash;
  final double qris;
  final double bankTransfer;
  final double accountsReceivable;
  final double inventory;
  final double total;

  CurrentAssets({
    required this.cashAndEquivalents,
    required this.cash,
    required this.qris,
    required this.bankTransfer,
    required this.accountsReceivable,
    required this.inventory,
    required this.total,
  });

  factory CurrentAssets.fromJson(Map<String, dynamic> json) {
    return CurrentAssets(
      cashAndEquivalents: (json['cash_and_equivalents'] ?? 0).toDouble(),
      cash: (json['cash'] ?? 0).toDouble(),
      qris: (json['qris'] ?? 0).toDouble(),
      bankTransfer: (json['bank_transfer'] ?? 0).toDouble(),
      accountsReceivable: (json['accounts_receivable'] ?? 0).toDouble(),
      inventory: (json['inventory'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class FixedAssets {
  final double propertyPlantEquipment;
  final double total;

  FixedAssets({required this.propertyPlantEquipment, required this.total});

  factory FixedAssets.fromJson(Map<String, dynamic> json) {
    return FixedAssets(
      propertyPlantEquipment:
          (json['property_plant_equipment_net'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class Liabilities {
  final CurrentLiabilities currentLiabilities;
  final LongTermLiabilities longTermLiabilities;

  Liabilities({
    required this.currentLiabilities,
    required this.longTermLiabilities,
  });

  factory Liabilities.fromJson(Map<String, dynamic> json) {
    return Liabilities(
      currentLiabilities: CurrentLiabilities.fromJson(
        json['current_liabilities'] ?? {},
      ),
      longTermLiabilities: LongTermLiabilities.fromJson(
        json['long_term_liabilities'] ?? {},
      ),
    );
  }
}

class CurrentLiabilities {
  final double accountsPayable;
  final double shortTermLoans;
  final double total;

  CurrentLiabilities({
    required this.accountsPayable,
    required this.shortTermLoans,
    required this.total,
  });

  factory CurrentLiabilities.fromJson(Map<String, dynamic> json) {
    return CurrentLiabilities(
      accountsPayable: (json['accounts_payable'] ?? 0).toDouble(),
      shortTermLoans: (json['short_term_loans'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class LongTermLiabilities {
  final double longTermLoans;
  final double total;

  LongTermLiabilities({required this.longTermLoans, required this.total});

  factory LongTermLiabilities.fromJson(Map<String, dynamic> json) {
    return LongTermLiabilities(
      longTermLoans: (json['long_term_loans'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class Equity {
  final double ownerCapital;
  final double retainedEarnings;
  final double total;

  Equity({
    required this.ownerCapital,
    required this.retainedEarnings,
    required this.total,
  });

  factory Equity.fromJson(Map<String, dynamic> json) {
    return Equity(
      ownerCapital: (json['owner_capital'] ?? 0).toDouble(),
      retainedEarnings: (json['retained_earnings'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
    );
  }
}

class Totals {
  final double totalAssets;
  final double totalLiabilities;
  final double totalEquity;
  final double balanceCheck;

  Totals({
    required this.totalAssets,
    required this.totalLiabilities,
    required this.totalEquity,
    required this.balanceCheck,
  });

  factory Totals.fromJson(Map<String, dynamic> json) {
    return Totals(
      totalAssets: (json['total_assets'] ?? 0).toDouble(),
      totalLiabilities: (json['total_liabilities'] ?? 0).toDouble(),
      totalEquity: (json['total_equity'] ?? 0).toDouble(),
      balanceCheck: (json['balance_check'] ?? 0).toDouble(),
    );
  }
}

class OutletInfo {
  final bool isAllOutlets;
  final int selectedCount;
  final int totalCount;
  final String outletNames;

  OutletInfo({
    required this.isAllOutlets,
    required this.selectedCount,
    required this.totalCount,
    required this.outletNames,
  });

  factory OutletInfo.fromJson(Map<String, dynamic> json) {
    return OutletInfo(
      isAllOutlets: json['is_all_outlets'] ?? true,
      selectedCount: json['selected_count'] ?? 0,
      totalCount: json['total_count'] ?? 0,
      outletNames: json['outlet_names'] ?? 'Semua Outlet',
    );
  }
}
