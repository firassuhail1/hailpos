import 'package:flutter/material.dart';
import 'package:pos/controller/owner_profit_loss_controller.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class OwnerProfitLossPage extends StatefulWidget {
  const OwnerProfitLossPage({Key? key}) : super(key: key);

  @override
  State<OwnerProfitLossPage> createState() => _OwnerProfitLossPageState();
}

class _OwnerProfitLossPageState extends State<OwnerProfitLossPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OwnerProfitLossController>(
        context,
        listen: false,
      ).loadProfitLoss();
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
        'Profit & Loss Statement',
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
    return Consumer<OwnerProfitLossController>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.profitLossData == null) {
          return _buildLoadingState();
        }

        if (provider.errorMessage != null && provider.profitLossData == null) {
          return _buildErrorState(provider.errorMessage!, provider);
        }

        if (provider.profitLossData == null) {
          return const Center(child: Text('No data available'));
        }

        return RefreshIndicator(
          color: const Color(0xFF00BCD4),
          onRefresh: () => provider.loadProfitLoss(isRefresh: true),
          child: CustomScrollView(
            slivers: [
              // Period Selector & Comparison Toggle
              SliverToBoxAdapter(child: _buildHeader(provider)),

              // Summary Cards
              SliverToBoxAdapter(
                child: _buildSummaryCards(
                  provider.profitLossData!.currentPeriod,
                  provider.profitLossData!.previousPeriod,
                  provider.showComparison,
                ),
              ),

              // Profit & Loss Statement
              SliverToBoxAdapter(
                child: _buildProfitLossStatement(
                  provider.profitLossData!.currentPeriod,
                  provider.profitLossData!.previousPeriod,
                  provider.showComparison,
                ),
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

  Widget _buildErrorState(String error, OwnerProfitLossController provider) {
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
              onPressed: () => provider.loadProfitLoss(),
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

  Widget _buildHeader(OwnerProfitLossController provider) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
              Row(
                children: [
                  Text(
                    'Compare',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Switch(
                    value: provider.showComparison,
                    onChanged: (_) => provider.toggleComparison(),
                    activeColor: const Color(0xFF00BCD4),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              _buildPeriodChip('This Month', 'this_month', provider),
              _buildPeriodChip('Last Month', 'last_month', provider),
              _buildPeriodChip('This Year', 'this_year', provider),
              _buildCustomRangeChip(context, provider),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodChip(
    String label,
    String value,
    OwnerProfitLossController provider,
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
    OwnerProfitLossController provider,
  ) {
    return ActionChip(
      avatar: const Icon(Icons.date_range, size: 16, color: Color(0xFF00838F)),
      label: const Text('Custom Range'),
      backgroundColor: const Color(0xFFE0F2F1),
      labelStyle: const TextStyle(
        color: Color(0xFF00838F),
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      onPressed: () => _showCustomDatePicker(context, provider),
    );
  }

  Future<void> _showCustomDatePicker(
    BuildContext context,
    OwnerProfitLossController provider,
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

  Widget _buildSummaryCards(
    ProfitLossStatement current,
    ProfitLossStatement? previous,
    bool showComparison,
  ) {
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
                  'Revenue',
                  current.revenue.totalRevenue,
                  previous?.revenue.totalRevenue,
                  showComparison,
                  Icons.trending_up,
                  const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Gross Profit',
                  current.grossProfit,
                  previous?.grossProfit,
                  showComparison,
                  Icons.attach_money,
                  const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Operating Profit',
                  current.operatingProfit,
                  previous?.operatingProfit,
                  showComparison,
                  Icons.analytics,
                  const Color(0xFF00BCD4),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Net Profit',
                  current.netProfit,
                  previous?.netProfit,
                  showComparison,
                  Icons.account_balance_wallet,
                  current.netProfit >= 0 ? const Color(0xFF10B981) : Colors.red,
                  subtitle: '${current.netProfitMargin.toStringAsFixed(1)}%',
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
    double current,
    double? previous,
    bool showComparison,
    IconData icon,
    Color color, {
    String? subtitle,
  }) {
    double? growth;
    if (showComparison && previous != null && previous != 0) {
      growth = ((current - previous) / previous.abs()) * 100;
    }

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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (growth != null && growth != 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color:
                        growth >= 0
                            ? Colors.green.withOpacity(0.1)
                            : Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        growth >= 0 ? Icons.arrow_upward : Icons.arrow_downward,
                        size: 12,
                        color: growth >= 0 ? Colors.green : Colors.red,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        '${growth.abs().toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: growth >= 0 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(
            'Rp ${_formatNumber(current)}',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProfitLossStatement(
    ProfitLossStatement current,
    ProfitLossStatement? previous,
    bool showComparison,
  ) {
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

          // REVENUE SECTION
          _buildSectionHeader('REVENUE'),
          _buildLineItem(
            'Sales Revenue',
            current.revenue.salesRevenue,
            previous?.revenue.salesRevenue,
            showComparison,
          ),
          _buildLineItem(
            'Other Income',
            current.revenue.otherIncome,
            previous?.revenue.otherIncome,
            showComparison,
          ),
          _buildTotalLine(
            'Total Revenue',
            current.revenue.totalRevenue,
            previous?.revenue.totalRevenue,
            showComparison,
          ),

          const SizedBox(height: 16),

          // COGS SECTION
          _buildSectionHeader('COST OF REVENUE'),
          _buildLineItem(
            'Cost of Goods Sold',
            current.costOfRevenue.cogs,
            previous?.costOfRevenue.cogs,
            showComparison,
          ),

          const SizedBox(height: 16),
          _buildTotalLine(
            'GROSS PROFIT',
            current.grossProfit,
            previous?.grossProfit,
            showComparison,
            isHighlight: true,
            color: const Color(0xFF10B981),
          ),
          _buildMarginLine(
            'Gross Profit Margin',
            current.grossProfitMargin,
            previous?.grossProfitMargin,
            showComparison,
          ),

          const SizedBox(height: 16),

          // OPERATING EXPENSES SECTION
          _buildSectionHeader('OPERATING EXPENSES'),
          ...current.operatingExpenses.details.map((expense) {
            final prevExpense = previous?.operatingExpenses.details.firstWhere(
              (e) => e.category == expense.category,
              orElse: () => ExpenseDetail(category: '', amount: 0),
            );
            return _buildLineItem(
              expense.category,
              expense.amount,
              prevExpense?.amount,
              showComparison,
            );
          }),
          _buildTotalLine(
            'Total Operating Expenses',
            current.operatingExpenses.total,
            previous?.operatingExpenses.total,
            showComparison,
          ),

          const SizedBox(height: 16),
          _buildTotalLine(
            'OPERATING PROFIT (EBIT)',
            current.operatingProfit,
            previous?.operatingProfit,
            showComparison,
            isHighlight: true,
            color: const Color(0xFF00BCD4),
          ),

          const SizedBox(height: 16),

          // OTHER ITEMS SECTION
          _buildSectionHeader('OTHER INCOME/EXPENSES'),
          _buildLineItem(
            'Other Income',
            current.otherItems.otherIncome,
            previous?.otherItems.otherIncome,
            showComparison,
          ),
          _buildLineItem(
            'Interest Expense',
            current.otherItems.interestExpense,
            previous?.otherItems.interestExpense,
            showComparison,
          ),

          const SizedBox(height: 16),
          _buildTotalLine(
            'PROFIT BEFORE TAX',
            current.profitBeforeTax,
            previous?.profitBeforeTax,
            showComparison,
            isHighlight: true,
            color: const Color(0xFF8B5CF6),
          ),

          const SizedBox(height: 16),
          _buildLineItem(
            'Tax Expense',
            current.taxExpense,
            previous?.taxExpense,
            showComparison,
          ),

          const SizedBox(height: 16),
          _buildTotalLine(
            'NET PROFIT',
            current.netProfit,
            previous?.netProfit,
            showComparison,
            isHighlight: true,
            color:
                current.netProfit >= 0 ? const Color(0xFF10B981) : Colors.red,
            isBold: true,
          ),
          _buildMarginLine(
            'Net Profit Margin',
            current.netProfitMargin,
            previous?.netProfitMargin,
            showComparison,
            isBold: true,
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

  Widget _buildLineItem(
    String label,
    double current,
    double? previous,
    bool showComparison,
  ) {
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
              'Rp ${_formatNumber(current)}',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1A202C),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          if (showComparison && previous != null)
            Expanded(
              flex: 2,
              child: Text(
                'Rp ${_formatNumber(previous)}',
                style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
                textAlign: TextAlign.right,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTotalLine(
    String label,
    double current,
    double? previous,
    bool showComparison, {
    bool isHighlight = false,
    Color? color,
    bool isBold = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color:
            isHighlight
                ? (color ?? const Color(0xFF00BCD4)).withOpacity(0.1)
                : null,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: (color ?? const Color(0xFF00BCD4)).withOpacity(0.3),
          width: 1,
        ),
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
                color: color ?? const Color(0xFF1A202C),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Rp ${_formatNumber(current)}',
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: color ?? const Color(0xFF1A202C),
              ),
              textAlign: TextAlign.right,
            ),
          ),
          if (showComparison && previous != null)
            Expanded(
              flex: 2,
              child: Text(
                'Rp ${_formatNumber(previous)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF6B7280),
                ),
                textAlign: TextAlign.right,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMarginLine(
    String label,
    double current,
    double? previous,
    bool showComparison, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF6B7280),
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${current.toStringAsFixed(2)}%',
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: const Color(0xFF6B7280),
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          if (showComparison && previous != null)
            Expanded(
              flex: 2,
              child: Text(
                '${previous.toStringAsFixed(2)}%',
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Color(0xFF6B7280),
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
}
