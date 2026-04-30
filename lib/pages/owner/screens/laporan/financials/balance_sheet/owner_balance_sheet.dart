import 'package:flutter/material.dart';
import 'package:pos/controller/owner_balance_sheet_controller.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

class OwnerBalanceSheetPage extends StatefulWidget {
  const OwnerBalanceSheetPage({Key? key}) : super(key: key);

  @override
  State<OwnerBalanceSheetPage> createState() => _OwnerBalanceSheetPageState();
}

class _OwnerBalanceSheetPageState extends State<OwnerBalanceSheetPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OwnerBalanceSheetController>(
        context,
        listen: false,
      ).loadBalanceSheet();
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
        'Balance Sheet',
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
    return Consumer<OwnerBalanceSheetController>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.balanceSheetData == null) {
          return _buildLoadingState();
        }

        if (provider.errorMessage != null &&
            provider.balanceSheetData == null) {
          return _buildErrorState(provider.errorMessage!, provider);
        }

        if (provider.balanceSheetData == null) {
          return const Center(child: Text('No data available'));
        }

        return RefreshIndicator(
          color: const Color(0xFF00BCD4),
          onRefresh: () => provider.loadBalanceSheet(isRefresh: true),
          child: CustomScrollView(
            slivers: [
              // Date Selector
              SliverToBoxAdapter(child: _buildHeader(provider)),

              // Summary Cards
              SliverToBoxAdapter(
                child: _buildSummaryCards(
                  provider.balanceSheetData!.balanceSheet,
                ),
              ),

              // Charts
              SliverToBoxAdapter(
                child: _buildCharts(provider.balanceSheetData!.balanceSheet),
              ),

              // Balance Sheet Statement
              SliverToBoxAdapter(
                child: _buildBalanceSheet(
                  provider.balanceSheetData!.balanceSheet,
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

  Widget _buildErrorState(String error, OwnerBalanceSheetController provider) {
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
              onPressed: () => provider.loadBalanceSheet(),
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

  Widget _buildHeader(OwnerBalanceSheetController provider) {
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
      child: Row(
        children: [
          const Icon(Icons.calendar_today, color: Color(0xFF00BCD4), size: 20),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'As of Date',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A202C),
              ),
            ),
          ),
          OutlinedButton.icon(
            onPressed: () async {
              final date = await showDatePicker(
                context: context,
                initialDate: DateTime.now(),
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
              if (date != null) {
                provider.updateAsOfDate(DateFormat('yyyy-MM-dd').format(date));
              }
            },
            icon: const Icon(Icons.calendar_today, size: 16),
            label: Text(provider.asOfDate ?? 'Today'),
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFF00BCD4),
              side: const BorderSide(color: Color(0xFF00BCD4)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(BalanceSheet bs) {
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
                  'Total Assets',
                  bs.totals.totalAssets,
                  Icons.business,
                  const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Total Liabilities',
                  bs.totals.totalLiabilities,
                  Icons.warning,
                  Colors.red,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Equity',
                  bs.totals.totalEquity,
                  Icons.account_balance,
                  const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Debt-to-Equity',
                  bs.totals.totalEquity != 0
                      ? bs.totals.totalLiabilities / bs.totals.totalEquity
                      : 0,
                  Icons.balance,
                  const Color(0xFF8B5CF6),
                  isRatio: true,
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
    double value,
    IconData icon,
    Color color, {
    bool isRatio = false,
  }) {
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
            isRatio ? value.toStringAsFixed(2) : 'Rp ${_formatNumber(value)}',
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

  Widget _buildCharts(BalanceSheet bs) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(child: _buildAssetDistribution(bs.assets)),
          const SizedBox(width: 12),
          Expanded(child: _buildLiabilityEquity(bs.liabilities, bs.equity)),
        ],
      ),
    );
  }

  Widget _buildAssetDistribution(Assets assets) {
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
            children: const [
              Icon(Icons.pie_chart, color: Color(0xFF3B82F6), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Asset Distribution',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 30,
                sections: [
                  PieChartSectionData(
                    color: const Color(0xFF00BCD4),
                    value: assets.currentAssets.total,
                    title:
                        '${((assets.currentAssets.total / (assets.currentAssets.total + assets.fixedAssets.total)) * 100).toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  PieChartSectionData(
                    color: const Color(0xFF3B82F6),
                    value: assets.fixedAssets.total,
                    title:
                        '${((assets.fixedAssets.total / (assets.currentAssets.total + assets.fixedAssets.total)) * 100).toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildLegendItem('Current Assets', const Color(0xFF00BCD4)),
          const SizedBox(height: 4),
          _buildLegendItem('Fixed Assets', const Color(0xFF3B82F6)),
        ],
      ),
    );
  }

  Widget _buildLiabilityEquity(Liabilities liab, Equity equity) {
    final totalLiab =
        liab.currentLiabilities.total + liab.longTermLiabilities.total;
    final total = totalLiab + equity.total;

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
            children: const [
              Icon(Icons.pie_chart, color: Color(0xFF10B981), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Liabilities & Equity',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 140,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 30,
                sections: [
                  PieChartSectionData(
                    color: Colors.red,
                    value: totalLiab,
                    title: '${((totalLiab / total) * 100).toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  PieChartSectionData(
                    color: const Color(0xFF10B981),
                    value: equity.total,
                    title:
                        '${((equity.total / total) * 100).toStringAsFixed(0)}%',
                    radius: 45,
                    titleStyle: const TextStyle(
                      fontSize: 11,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildLegendItem('Liabilities', Colors.red),
          const SizedBox(height: 4),
          _buildLegendItem('Equity', const Color(0xFF10B981)),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: Color(0xFF6B7280)),
        ),
      ],
    );
  }

  Widget _buildBalanceSheet(BalanceSheet bs) {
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

          // ASSETS
          _buildSectionHeader('ASSETS'),
          _buildSubSectionHeader('Current Assets'),
          _buildLineItem(
            'Cash & Cash Equivalents',
            bs.assets.currentAssets.cashAndEquivalents,
          ),
          _buildLineItem(' - Cash', bs.assets.currentAssets.cash),
          _buildLineItem(' - QRIS', bs.assets.currentAssets.qris),
          _buildLineItem(
            ' - Bank Transfer',
            bs.assets.currentAssets.bankTransfer,
          ),
          _buildLineItem(
            'Accounts Receivable',
            bs.assets.currentAssets.accountsReceivable,
          ),
          _buildLineItem('Inventory', bs.assets.currentAssets.inventory),
          _buildSubTotalLine(
            'Total Current Assets',
            bs.assets.currentAssets.total,
          ),

          const SizedBox(height: 12),
          _buildSubSectionHeader('Fixed Assets'),
          _buildLineItem(
            'Property, Plant & Equipment',
            bs.assets.fixedAssets.propertyPlantEquipment,
          ),
          _buildSubTotalLine('Total Fixed Assets', bs.assets.fixedAssets.total),

          const SizedBox(height: 12),
          _buildTotalLine(
            'TOTAL ASSETS',
            bs.totals.totalAssets,
            color: const Color(0xFF3B82F6),
          ),

          const SizedBox(height: 24),

          // LIABILITIES
          _buildSectionHeader('LIABILITIES'),
          _buildSubSectionHeader('Current Liabilities'),
          _buildLineItem(
            'Accounts Payable',
            bs.liabilities.currentLiabilities.accountsPayable,
          ),
          _buildLineItem(
            'Short-term Loans',
            bs.liabilities.currentLiabilities.shortTermLoans,
          ),
          _buildSubTotalLine(
            'Total Current Liabilities',
            bs.liabilities.currentLiabilities.total,
          ),

          const SizedBox(height: 12),
          _buildSubSectionHeader('Long-term Liabilities'),
          _buildLineItem(
            'Long-term Loans',
            bs.liabilities.longTermLiabilities.longTermLoans,
          ),
          _buildSubTotalLine(
            'Total Long-term Liabilities',
            bs.liabilities.longTermLiabilities.total,
          ),

          const SizedBox(height: 12),
          _buildTotalLine(
            'TOTAL LIABILITIES',
            bs.totals.totalLiabilities,
            color: Colors.red,
          ),

          const SizedBox(height: 24),

          // EQUITY
          _buildSectionHeader('EQUITY'),
          _buildLineItem('Owner\'s Capital', bs.equity.ownerCapital),
          _buildLineItem('Retained Earnings', bs.equity.retainedEarnings),
          _buildTotalLine(
            'TOTAL EQUITY',
            bs.totals.totalEquity,
            color: const Color(0xFF10B981),
          ),

          const SizedBox(height: 24),

          // TOTAL LIABILITIES + EQUITY
          _buildTotalLine(
            'TOTAL LIABILITIES & EQUITY',
            bs.totals.totalLiabilities + bs.totals.totalEquity,
            isBold: true,
            isHighlight: true,
            color: const Color(0xFF00BCD4),
          ),

          if (bs.totals.balanceCheck.abs() > 0.01)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.red, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Balance Check: Rp ${_formatNumber(bs.totals.balanceCheck)}',
                        style: const TextStyle(
                          color: Colors.red,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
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
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Color(0xFF00BCD4),
        ),
      ),
    );
  }

  Widget _buildSubSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 4),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF6B7280),
        ),
      ),
    );
  }

  Widget _buildLineItem(String label, double amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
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
              'Rp ${_formatNumber(amount)}',
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1A202C),
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubTotalLine(String label, double amount) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey[300]!)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A202C),
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              'Rp ${_formatNumber(amount)}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1A202C),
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
    final effectiveColor = color ?? const Color(0xFF00BCD4);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: isHighlight ? effectiveColor.withOpacity(0.1) : null,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: effectiveColor.withOpacity(0.3), width: 1.5),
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
}
