import 'package:flutter/material.dart';
import 'package:pos/controller/owner_cashflow_controller.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class OwnerCashFlowPage extends StatefulWidget {
  const OwnerCashFlowPage({Key? key}) : super(key: key);

  @override
  State<OwnerCashFlowPage> createState() => _OwnerCashFlowPageState();
}

class _OwnerCashFlowPageState extends State<OwnerCashFlowPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OwnerCashFlowController>(
        context,
        listen: false,
      ).loadCashFlow();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Cash Flow Statement',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      // actions: [
      //   PopupMenuButton<String>(
      //     icon: const Icon(Icons.download, color: Colors.white),
      //     shape: RoundedRectangleBorder(
      //       borderRadius: BorderRadius.circular(12),
      //     ),
      //     onSelected: (value) {
      //       ScaffoldMessenger.of(context).showSnackBar(
      //         SnackBar(
      //           content: Text('Export $value'),
      //           backgroundColor: const Color(0xFF00BCD4),
      //         ),
      //       );
      //     },
      //     itemBuilder:
      //         (context) => [
      //           const PopupMenuItem(
      //             value: 'excel',
      //             child: Row(
      //               children: [
      //                 Icon(Icons.table_chart, color: Color(0xFF00BCD4)),
      //                 SizedBox(width: 12),
      //                 Text('Export Excel'),
      //               ],
      //             ),
      //           ),
      //           const PopupMenuItem(
      //             value: 'pdf',
      //             child: Row(
      //               children: [
      //                 Icon(Icons.picture_as_pdf, color: Color(0xFF00BCD4)),
      //                 SizedBox(width: 12),
      //                 Text('Export PDF'),
      //               ],
      //             ),
      //           ),
      //         ],
      //   ),
      //   const SizedBox(width: 8),
      // ],
    );
  }

  Widget _buildBody() {
    return Consumer<OwnerCashFlowController>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.cashFlowData == null) {
          return _buildLoadingState();
        }

        if (provider.errorMessage != null && provider.cashFlowData == null) {
          return _buildErrorState(provider.errorMessage!, provider);
        }

        if (provider.cashFlowData == null) {
          return const Center(child: Text('No data available'));
        }

        return RefreshIndicator(
          color: const Color(0xFF00BCD4),
          onRefresh: () => provider.loadCashFlow(isRefresh: true),
          child: CustomScrollView(
            slivers: [
              // Period Selector
              SliverToBoxAdapter(child: _buildHeader(provider)),

              // Summary Cards
              SliverToBoxAdapter(
                child: _buildSummaryCards(provider.cashFlowData!.cashFlow),
              ),

              // Cash Flow Chart
              SliverToBoxAdapter(
                child: _buildCashFlowChart(provider.cashFlowData!.cashFlow),
              ),

              // Cash Flow Statement
              SliverToBoxAdapter(
                child: _buildCashFlowStatement(provider.cashFlowData!.cashFlow),
              ),

              // Bottom padding
              const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: Color(0xFF00BCD4)),
          const SizedBox(height: 16),
          Text(
            'Loading statement...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, OwnerCashFlowController provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.red[50],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 48,
                color: Colors.red[400],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Failed to Load Statement',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => provider.loadCashFlow(),
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00BCD4),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(OwnerCashFlowController provider) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.filter_list, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Filter Period',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildPeriodChip('Today', 'today', provider),
              _buildPeriodChip('Yesterday', 'yesterday', provider),
              _buildPeriodChip('This Month', 'this_month', provider),
              _buildPeriodChip('Last Month', 'last_month', provider),
              _buildPeriodChip('This Year', 'this_year', provider),
              _buildCustomRangeChip(context, 'custom', provider),
            ],
          ),

          // ✨ DESAIN TANGGAL CUSTOM
          if (provider.customStartDate != null &&
              provider.customEndDate != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Color(0xFF00BCD4).withOpacity(0.1),
                    Color(0xFF00ACC1).withOpacity(0.05),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Color(0xFF00BCD4).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  // Start Date
                  Expanded(
                    child: _buildDateDisplay(
                      label: 'Start Date',
                      date: provider.customStartDate!,
                      icon: Icons.calendar_today,
                    ),
                  ),

                  // Separator
                  Container(
                    height: 40,
                    width: 1,
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    color: Color(0xFF00BCD4).withOpacity(0.3),
                  ),

                  // End Date
                  Expanded(
                    child: _buildDateDisplay(
                      label: 'End Date',
                      date: provider.customEndDate!,
                      icon: Icons.event,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // Helper widget untuk display tanggal
  Widget _buildDateDisplay({
    required String label,
    required String date,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Color(0xFF00BCD4)),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          date,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A202C),
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodChip(
    String label,
    String value,
    OwnerCashFlowController provider,
  ) {
    bool isSelected = provider.selectedPeriod == value;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      selectedColor: const Color(0xFF00BCD4),
      backgroundColor: const Color(0xFFE0F2F1),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF00838F),
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      onSelected: (selected) {
        if (selected) provider.updatePeriod(value);
      },
    );
  }

  Widget _buildCustomRangeChip(
    BuildContext context,
    String value,
    OwnerCashFlowController provider,
  ) {
    bool isSelected = provider.selectedPeriod == value;
    return ActionChip(
      avatar: Icon(
        Icons.date_range,
        size: 16,
        color: isSelected ? Colors.white : const Color(0xFF00838F),
      ),
      label: const Text('Custom Range'),
      backgroundColor: isSelected ? const Color(0xFF00838F) : Color(0xFFE0F2F1),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : const Color(0xFF00838F),
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
      ),
      onPressed: () => _showCustomDatePicker(context, provider),
    );
  }

  Future<void> _showCustomDatePicker(
    BuildContext context,
    OwnerCashFlowController provider,
  ) async {
    DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF00BCD4),
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      provider.updateCustomDateRange(
        DateFormat('yyyy-MM-dd').format(picked.start),
        DateFormat('yyyy-MM-dd').format(picked.end),
      );
    }
  }

  Widget _buildSummaryCards(CashFlowStatement cashFlow) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Operating',
                  cashFlow.operatingActivities.netOperatingCash,
                  Icons.business,
                  const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Investing',
                  cashFlow.investingActivities.netInvestingCash,
                  Icons.trending_down,
                  const Color(0xFF3B82F6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Financing',
                  cashFlow.financingActivities.netFinancingCash,
                  Icons.account_balance,
                  const Color(0xFF8B5CF6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Net Cash Flow',
                  cashFlow.netCashFlow,
                  Icons.account_balance_wallet,
                  cashFlow.netCashFlow >= 0
                      ? const Color(0xFF00BCD4)
                      : Colors.red,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    double amount,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(
            'Rp ${_formatNumber(amount)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCashFlowChart(CashFlowStatement cashFlow) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.waterfall_chart, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Cash Flow Waterfall',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 250,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: _getMaxY(cashFlow) * 1.2,
                minY: _getMinY(cashFlow) * 1.2,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: const Color(0xFFE5E7EB),
                      strokeWidth: 1,
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 50,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatCurrency(value),
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6B7280),
                          ),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        switch (value.toInt()) {
                          case 0:
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Operating',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            );
                          case 1:
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Investing',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            );
                          case 2:
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Financing',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF6B7280),
                                ),
                              ),
                            );
                          case 3:
                            return const Padding(
                              padding: EdgeInsets.only(top: 8),
                              child: Text(
                                'Net CF',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A202C),
                                ),
                              ),
                            );
                          default:
                            return const Text('');
                        }
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: const Border(
                    bottom: BorderSide(color: Color(0xFFE5E7EB)),
                    left: BorderSide(color: Color(0xFFE5E7EB)),
                  ),
                ),
                barGroups: [
                  BarChartGroupData(
                    x: 0,
                    barRods: [
                      BarChartRodData(
                        toY: cashFlow.operatingActivities.netOperatingCash,
                        color:
                            cashFlow.operatingActivities.netOperatingCash >= 0
                                ? const Color(0xFF10B981)
                                : Colors.red,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 1,
                    barRods: [
                      BarChartRodData(
                        toY: cashFlow.investingActivities.netInvestingCash,
                        color:
                            cashFlow.investingActivities.netInvestingCash >= 0
                                ? const Color(0xFF10B981)
                                : Colors.red,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 2,
                    barRods: [
                      BarChartRodData(
                        toY: cashFlow.financingActivities.netFinancingCash,
                        color:
                            cashFlow.financingActivities.netFinancingCash >= 0
                                ? const Color(0xFF10B981)
                                : Colors.red,
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  ),
                  BarChartGroupData(
                    x: 3,
                    barRods: [
                      BarChartRodData(
                        toY: cashFlow.netCashFlow,
                        color:
                            cashFlow.netCashFlow >= 0
                                ? const Color(0xFF00BCD4)
                                : const Color(0xFFF59E0B),
                        width: 40,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getMaxY(CashFlowStatement cf) {
    final values = [
      cf.operatingActivities.netOperatingCash,
      cf.investingActivities.netInvestingCash,
      cf.financingActivities.netFinancingCash,
      cf.netCashFlow,
    ];
    return values.reduce((a, b) => a > b ? a : b);
  }

  double _getMinY(CashFlowStatement cf) {
    final values = [
      cf.operatingActivities.netOperatingCash,
      cf.investingActivities.netInvestingCash,
      cf.financingActivities.netFinancingCash,
      cf.netCashFlow,
    ];
    return values.reduce((a, b) => a < b ? a : b);
  }

  Widget _buildCashFlowStatement(CashFlowStatement cashFlow) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.receipt_long, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Detailed Statement',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // OPERATING ACTIVITIES
          _buildSectionHeader('CASH FLOWS FROM OPERATING ACTIVITIES'),
          _buildCashItem(
            'Cash from Sales',
            cashFlow.operatingActivities.cashFromSales,
          ),
          _buildCashItem(
            'Cash for Expenses',
            -cashFlow.operatingActivities.cashForExpenses,
          ),
          _buildCashItem(
            'Cash for Salaries',
            -cashFlow.operatingActivities.cashForSalaries,
          ),
          _buildCashItem(
            'Cash to Suppliers',
            -cashFlow.operatingActivities.cashToSuppliers,
          ),
          _buildTotalLine(
            'Net Cash from Operating Activities',
            cashFlow.operatingActivities.netOperatingCash,
            color: const Color(0xFF10B981),
          ),

          const SizedBox(height: 16),

          // INVESTING ACTIVITIES
          _buildSectionHeader('CASH FLOWS FROM INVESTING ACTIVITIES'),
          _buildCashItem(
            'Asset Purchases',
            cashFlow.investingActivities.assetPurchases,
          ),
          _buildCashItem(
            'Asset Sales',
            cashFlow.investingActivities.assetSales,
          ),
          _buildTotalLine(
            'Net Cash from Investing Activities',
            cashFlow.investingActivities.netInvestingCash,
            color: const Color(0xFF3B82F6),
          ),

          const SizedBox(height: 16),

          // FINANCING ACTIVITIES
          _buildSectionHeader('CASH FLOWS FROM FINANCING ACTIVITIES'),
          _buildCashItem(
            'Loan Proceeds',
            cashFlow.financingActivities.loanProceeds,
          ),
          _buildCashItem(
            'Loan Payments',
            cashFlow.financingActivities.loanPayments,
          ),
          _buildCashItem(
            'Owner Investments',
            cashFlow.financingActivities.ownerInvestments,
          ),
          _buildCashItem(
            'Owner Withdrawals',
            cashFlow.financingActivities.ownerWithdrawals,
          ),
          _buildTotalLine(
            'Net Cash from Financing Activities',
            cashFlow.financingActivities.netFinancingCash,
            color: const Color(0xFF8B5CF6),
          ),

          const SizedBox(height: 16),

          // NET CASH FLOW
          _buildTotalLine(
            'NET INCREASE/DECREASE IN CASH',
            cashFlow.netCashFlow,
            isHighlight: true,
            isBold: true,
            color: const Color(0xFF00BCD4),
          ),

          const SizedBox(height: 16),
          _buildCashItem('Opening Cash Balance', cashFlow.openingCashBalance),
          _buildTotalLine(
            'CLOSING CASH BALANCE',
            cashFlow.closingCashBalance,
            isHighlight: true,
            isBold: true,
            color: const Color(0xFF00BCD4),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Color(0xFF00BCD4),
        ),
      ),
    );
  }

  Widget _buildCashItem(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, color: Color(0xFF1A202C)),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Rp ${_formatNumber(amount.abs())}',
              style: TextStyle(
                fontSize: 13,
                color: amount < 0 ? Colors.red : const Color(0xFF1A202C),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalLine(
    String label,
    double amount, {
    bool isHighlight = false,
    Color? color,
    bool isBold = false,
  }) {
    final effectiveColor =
        color ?? (amount >= 0 ? const Color(0xFF10B981) : Colors.red);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isHighlight ? effectiveColor.withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: effectiveColor.withOpacity(0.3), width: 1),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: effectiveColor,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Rp ${_formatNumber(amount)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: effectiveColor,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double number) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(number);
  }

  String _formatCurrency(double value) {
    if (value.abs() >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value.abs() >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }
}
