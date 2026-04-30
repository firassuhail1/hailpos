import 'package:flutter/material.dart';
import 'package:pos/controller/owner_financial_dashboard_controller.dart';
import 'package:pos/models/OwnerFinancialDashboard.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/pages/owner/screens/laporan/financials/balance_sheet/owner_balance_sheet.dart';
import 'package:pos/pages/owner/screens/laporan/financials/cash_flow/owner_cash_flow.dart';
import 'package:pos/pages/owner/screens/laporan/financials/profit_n_loss/owner_profit_n_loss.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class OwnerFinancialDashboardPage extends StatefulWidget {
  const OwnerFinancialDashboardPage({Key? key}) : super(key: key);

  @override
  State<OwnerFinancialDashboardPage> createState() =>
      _OwnerFinancialDashboardPageState();
}

class _OwnerFinancialDashboardPageState
    extends State<OwnerFinancialDashboardPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<OwnerFinancialDashboardController>(
        context,
        listen: false,
      );
      provider.loadOutlets(); // TAMBAHAN: Load outlets
      provider.loadFinancialDashboard();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: OwnerDrawer(currentRoute: 'financial_report'),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Financial Dashboard',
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
      //       // Handle export actions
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

  // Tambahkan method baru untuk outlet filter
  Widget _buildOutletFilter(OwnerFinancialDashboardController provider) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
              Icon(Icons.store, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Filter Outlet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Display current selection
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFE0F2F1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  provider.isAllOutletsSelected
                      ? Icons.business
                      : Icons.store_outlined,
                  color: const Color(0xFF00BCD4),
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    provider.dashboardData?.outletInfo?.outletNames ??
                        'Memuat...',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF00838F),
                    ),
                  ),
                ),
                Text(
                  '${provider.dashboardData?.outletInfo?.selectedCount ?? 0}/${provider.dashboardData?.outletInfo?.totalCount ?? 0}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Outlet selection chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // "All Outlets" chip
              FilterChip(
                label: const Text('Semua Outlet'),
                selected: provider.isAllOutletsSelected,
                selectedColor: const Color(0xFF00BCD4),
                backgroundColor: const Color(0xFFE0F2F1),
                labelStyle: TextStyle(
                  color:
                      provider.isAllOutletsSelected
                          ? Colors.white
                          : const Color(0xFF00838F),
                  fontSize: 12,
                  fontWeight:
                      provider.isAllOutletsSelected
                          ? FontWeight.w600
                          : FontWeight.w500,
                ),
                onSelected: (selected) {
                  if (selected) {
                    provider.selectAllOutlets();
                  }
                },
              ),

              // Individual outlet chips
              ...provider.availableOutlets.map((outlet) {
                final isSelected = provider.selectedOutletIds.contains(
                  outlet.id,
                );
                return FilterChip(
                  label: Text(outlet.outletName),
                  selected: isSelected,
                  selectedColor: const Color(0xFF00BCD4),
                  backgroundColor: const Color(0xFFE0F2F1),
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : const Color(0xFF00838F),
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  ),
                  onSelected: (selected) {
                    provider.toggleOutlet(outlet.id);
                  },
                );
              }).toList(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return Consumer<OwnerFinancialDashboardController>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.dashboardData == null) {
          return _buildLoadingState();
        }

        if (provider.errorMessage != null && provider.dashboardData == null) {
          return _buildErrorState(provider.errorMessage!, provider);
        }

        if (provider.dashboardData == null) {
          return const Center(child: Text('No data available'));
        }

        return RefreshIndicator(
          color: const Color(0xFF00BCD4),
          onRefresh: () => provider.loadFinancialDashboard(isRefresh: true),
          child: CustomScrollView(
            slivers: [
              // Period Selector
              SliverToBoxAdapter(child: _buildFilters(provider)),

              // Outlet Filter
              SliverToBoxAdapter(child: _buildOutletFilter(provider)),

              // Quick Actions
              SliverToBoxAdapter(child: _buildQuickActions(context)),

              // Financial Summary Cards
              SliverToBoxAdapter(
                child: _buildKPISummary(provider.dashboardData!.summary),
              ),

              // Financial Health
              SliverToBoxAdapter(
                child: _buildFinancialHealthCard(
                  provider.dashboardData!.healthMetrics,
                ),
              ),

              // Revenue Trends Chart
              SliverToBoxAdapter(
                child: _buildRevenueTrendsChart(
                  provider.dashboardData!.revenueTrends,
                ),
              ),

              // Expense Breakdown & Cash Flow
              SliverToBoxAdapter(
                child: _buildExpenseAndCashFlowSection(
                  provider.dashboardData!.expenseBreakdown,
                  provider.dashboardData!.cashFlowSummary,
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
            'Loading dashboard...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(
    String error,
    OwnerFinancialDashboardController provider,
  ) {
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
              'Failed to Load Dashboard',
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
              onPressed: () => provider.loadFinancialDashboard(),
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

  Widget _buildFilters(OwnerFinancialDashboardController provider) {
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
              _buildPeriodChip('This Week', 'this_week', provider),
              _buildPeriodChip('Last Week', 'last_week', provider),
              _buildPeriodChip('This Month', 'this_month', provider),
              _buildPeriodChip('Last Month', 'last_month', provider),
              _buildPeriodChip('This Year', 'this_year', provider),
              _buildPeriodChip('Last Year', 'last_year', provider),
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

  Widget _buildPeriodChip(
    String label,
    String value,
    OwnerFinancialDashboardController provider,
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
    OwnerFinancialDashboardController provider,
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
    OwnerFinancialDashboardController provider,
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

  Widget _buildQuickActions(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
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
              Icon(Icons.flash_on, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Financial Reports',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.assessment,
                  label: 'Profit & Loss',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => OwnerProfitLossPage()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.money,
                  label: 'Cash Flow',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => OwnerCashFlowPage()),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.account_balance,
                  label: 'Balance Sheet',
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => OwnerBalanceSheetPage(),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          // const SizedBox(height: 8),
          // Row(
          //   children: [
          //     Expanded(
          //       child: _buildQuickActionButton(
          //         icon: Icons.account_balance,
          //         label: 'Balance Sheet',
          //         onTap: () {
          //           Navigator.of(context).push(
          //             MaterialPageRoute(
          //               builder: (_) => OwnerBalanceSheetPage(),
          //             ),
          //           );
          //         },
          //       ),
          //     ),
          //     const SizedBox(width: 12),
          //     Expanded(
          //       child: _buildQuickActionButton(
          //         icon: Icons.analytics,
          //         label: 'Analytics',
          //         onTap: () {
          //           ScaffoldMessenger.of(context).showSnackBar(
          //             const SnackBar(
          //               content: Text('Analytics coming soon'),
          //               backgroundColor: Color(0xFF00BCD4),
          //             ),
          //           );
          //         },
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return Material(
      color: const Color(0xFF00BCD4).withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: const Color(0xFF00BCD4), size: 24),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF00BCD4),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildKPISummary(FinancialSummary summary) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Financial Summary',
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
                child: _buildKPICard(
                  'Total Revenue',
                  'Rp ${_formatNumber(summary.totalRevenue)}',
                  Icons.trending_up,
                  const Color(0xFF10B981),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Gross Profit',
                  'Rp ${_formatNumber(summary.grossProfit)}',
                  Icons.attach_money,
                  const Color(0xFF00BCD4),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildKPICard(
                  'Net Profit',
                  'Rp ${_formatNumber(summary.netProfit)}',
                  Icons.account_balance_wallet,
                  summary.netProfit >= 0 ? const Color(0xFF10B981) : Colors.red,
                  subtitle:
                      '${summary.netProfitMargin.toStringAsFixed(1)}% margin',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Operating Expenses',
                  'Rp ${_formatNumber(summary.operatingExpenses)}',
                  Icons.money_off,
                  const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildKPICard(
                  'Total Assets',
                  'Rp ${_formatNumber(summary.totalAssets)}',
                  Icons.business,
                  const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Cash Balance',
                  'Rp ${_formatNumber(summary.cashBalance)}',
                  Icons.account_balance_wallet,
                  const Color(0xFF14B8A6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildKPICard(
                  'Total Liabilities',
                  'Rp ${_formatNumber(summary.totalLiabilities)}',
                  Icons.warning,
                  Colors.red,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Equity',
                  'Rp ${_formatNumber(summary.equity)}',
                  Icons.account_balance,
                  const Color(0xFF8B5CF6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKPICard(
    String title,
    String value,
    IconData icon,
    Color color, {
    String? subtitle,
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
            ],
          ),
          const SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          const SizedBox(height: 4),
          Text(
            value,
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

  Widget _buildFinancialHealthCard(HealthMetrics metrics) {
    Color healthColor = _getHealthColor(metrics.healthStatus);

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
                  Icon(
                    Icons.health_and_safety,
                    color: Color(0xFF00BCD4),
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Financial Health',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: healthColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  metrics.healthStatus.toUpperCase(),
                  style: TextStyle(
                    color: healthColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Center(child: _buildHealthScore(metrics.healthScore, healthColor)),
          const SizedBox(height: 16),
          _buildHealthMetricsGrid(metrics),
        ],
      ),
    );
  }

  Widget _buildHealthScore(double score, Color color) {
    return SizedBox(
      height: 120,
      width: 120,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 120,
            width: 120,
            child: CircularProgressIndicator(
              value: score / 100,
              strokeWidth: 12,
              backgroundColor: Colors.grey[200],
              color: color,
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                score.toStringAsFixed(0),
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              Text(
                'Health Score',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildHealthMetricsGrid(HealthMetrics metrics) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildMetricTile(
          'Current Ratio',
          metrics.currentRatio.toStringAsFixed(2),
        ),
        _buildMetricTile('Quick Ratio', metrics.quickRatio.toStringAsFixed(2)),
        _buildMetricTile(
          'D/E Ratio',
          metrics.debtToEquityRatio.toStringAsFixed(2),
        ),
        _buildMetricTile(
          'ROA',
          '${metrics.returnOnAssets.toStringAsFixed(1)}%',
        ),
        _buildMetricTile(
          'ROE',
          '${metrics.returnOnEquity.toStringAsFixed(1)}%',
        ),
      ],
    );
  }

  Widget _buildMetricTile(String label, String value) {
    return Container(
      width: (MediaQuery.of(context).size.width - 64) / 3,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFE0F2F1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF00BCD4),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(fontSize: 10, color: Color(0xFF6B7280)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueTrendsChart(List<RevenueTrend> trends) {
    if (trends.isEmpty) return const SizedBox();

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
              Icon(Icons.show_chart, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Revenue & Profit Trends',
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
            height: 200,
            child: LineChart(
              LineChartData(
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
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() >= trends.length) {
                          return const SizedBox();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            _formatPeriodLabel(trends[value.toInt()].period),
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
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
                lineBarsData: [
                  LineChartBarData(
                    spots:
                        trends.asMap().entries.map((entry) {
                          return FlSpot(
                            entry.key.toDouble(),
                            entry.value.revenue,
                          );
                        }).toList(),
                    isCurved: true,
                    color: const Color(0xFF00BCD4),
                    barWidth: 2.5,
                    dotData: FlDotData(show: trends.length < 15),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF00BCD4).withOpacity(0.1),
                    ),
                  ),
                  LineChartBarData(
                    spots:
                        trends.asMap().entries.map((entry) {
                          return FlSpot(
                            entry.key.toDouble(),
                            entry.value.profit,
                          );
                        }).toList(),
                    isCurved: true,
                    color: const Color(0xFF10B981),
                    barWidth: 2.5,
                    dotData: FlDotData(show: trends.length < 15),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF10B981).withOpacity(0.1),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildLegend('Revenue', const Color(0xFF00BCD4)),
              const SizedBox(width: 16),
              _buildLegend('Profit', const Color(0xFF10B981)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLegend(String label, Color color) {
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
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Widget _buildExpenseAndCashFlowSection(
    List<ExpenseBreakdown> expenses,
    CashFlowSummary cashFlow,
  ) {
    return Column(
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _buildExpenseBreakdownPie(expenses),
        ),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _buildCashFlowWaterfall(cashFlow),
        ),
      ],
    );
  }

  Widget _buildExpenseBreakdownPie(List<ExpenseBreakdown> expenses) {
    if (expenses.isEmpty) {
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
          children: [
            Row(
              children: const [
                Icon(Icons.pie_chart, color: Color(0xFF8B5CF6), size: 18),
                SizedBox(width: 8),
                Text(
                  'Expense Breakdown',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Center(child: Text('No expense data available')),
          ],
        ),
      );
    }

    final colors = [
      const Color(0xFF00BCD4),
      const Color(0xFFF59E0B),
      const Color(0xFF8B5CF6),
      const Color(0xFF10B981),
      Colors.red,
      const Color(0xFF3B82F6),
      Colors.amber,
      Colors.pink,
    ];

    final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);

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
              Icon(Icons.pie_chart, color: Color(0xFF8B5CF6), size: 18),
              SizedBox(width: 8),
              Text(
                'Expense Breakdown',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections:
                    expenses.take(8).toList().asMap().entries.map((entry) {
                      final percentage = (entry.value.amount / total * 100);
                      return PieChartSectionData(
                        color: colors[entry.key % colors.length],
                        value: entry.value.amount,
                        title: '${percentage.toStringAsFixed(0)}%',
                        radius: 50,
                        titleStyle: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      );
                    }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          ...expenses.take(8).toList().asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: colors[entry.key % colors.length],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      entry.value.category,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF1A202C),
                      ),
                    ),
                  ),
                  Text(
                    'Rp ${_formatNumber(entry.value.amount)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildCashFlowWaterfall(CashFlowSummary cashFlow) {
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
              Icon(Icons.waterfall_chart, color: Color(0xFF3B82F6), size: 18),
              SizedBox(width: 8),
              Text(
                'Cash Flow Summary',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A202C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCashFlowItem(
            'Operating Activities',
            cashFlow.operatingCashFlow,
            Icons.business,
          ),
          _buildCashFlowItem(
            'Investing Activities',
            cashFlow.investingCashFlow,
            Icons.trending_down,
          ),
          _buildCashFlowItem(
            'Financing Activities',
            cashFlow.financingCashFlow,
            Icons.account_balance,
          ),
          const Divider(height: 24, thickness: 1),
          _buildCashFlowItem(
            'Net Cash Flow',
            cashFlow.netCashFlow,
            Icons.account_balance_wallet,
            isBold: true,
          ),
        ],
      ),
    );
  }

  Widget _buildCashFlowItem(
    String label,
    double amount,
    IconData icon, {
    bool isBold = false,
  }) {
    Color color = amount >= 0 ? const Color(0xFF10B981) : Colors.red;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                color: const Color(0xFF1A202C),
              ),
            ),
          ),
          Text(
            'Rp ${_formatNumber(amount.abs())}',
            style: TextStyle(
              fontSize: 13,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getHealthColor(String status) {
    switch (status.toLowerCase()) {
      case 'excellent':
        return const Color(0xFF10B981);
      case 'good':
        return const Color(0xFF00BCD4);
      case 'fair':
        return const Color(0xFFF59E0B);
      case 'poor':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _formatNumber(double number) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(number);
  }

  String _formatCurrency(double value) {
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    } else if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(0)}K';
    }
    return value.toStringAsFixed(0);
  }

  String _formatPeriodLabel(String period) {
    try {
      if (period.contains(':')) {
        return DateFormat('HH:mm').format(DateTime.parse(period));
      } else if (period.length == 7) {
        return DateFormat('MMM').format(DateTime.parse('$period-01'));
      } else {
        return DateFormat('dd/MM').format(DateTime.parse(period));
      }
    } catch (e) {
      return period;
    }
  }
}
