import 'package:flutter/material.dart';
import 'package:pos/controller/owner_sales_report_controller.dart';
import 'package:pos/models/OwnerSalesReport.dart';
import 'package:pos/pages/owner/screens/drawer/owner_drawer.dart';
import 'package:pos/pages/owner/screens/laporan/sales/cashier_performances/cashier_performances.dart';
import 'package:pos/pages/owner/screens/laporan/sales/payment_analytics/payment_analytics.dart';
import 'package:pos/pages/owner/screens/laporan/sales/product_performances/product_performances.dart';
import 'package:pos/pages/owner/screens/laporan/sales/transactions/transaction_report.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

class OwnerSalesReportPage extends StatefulWidget {
  const OwnerSalesReportPage({Key? key}) : super(key: key);

  @override
  State<OwnerSalesReportPage> createState() => _OwnerSalesReportPageState();
}

class _OwnerSalesReportPageState extends State<OwnerSalesReportPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<OwnerSalesReportController>(
        context,
        listen: false,
      ).loadSalesReport();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: OwnerDrawer(currentRoute: 'sales_report'),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Sales Report',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        PopupMenuButton<String>(
          icon: const Icon(Icons.download, color: Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          onSelected: (value) async {
            final provider = Provider.of<OwnerSalesReportController>(
              context,
              listen: false,
            );
            if (value == 'excel') {
              await provider.exportExcel('sales_summary', 'excel');
              if (provider.errorMessage == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Berhasil melakukan export')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('gagal melakukan export')),
                );
              }
            } else if (value == 'pdf') {
              await provider.exportPdf();
              if (provider.errorMessage == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Berhasil melakukan export')),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('gagal melakukan export')),
                );
              }
            }
          },
          itemBuilder:
              (context) => [
                const PopupMenuItem(
                  value: 'excel',
                  child: Row(
                    children: [
                      Icon(Icons.table_chart, color: Color(0xFF00BCD4)),
                      SizedBox(width: 12),
                      Text('Export Excel'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'pdf',
                  child: Row(
                    children: [
                      Icon(Icons.picture_as_pdf, color: Color(0xFF00BCD4)),
                      SizedBox(width: 12),
                      Text('Export PDF'),
                    ],
                  ),
                ),
              ],
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<OwnerSalesReportController>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.reportData == null) {
          return _buildLoadingState();
        }

        if (provider.errorMessage != null && provider.reportData == null) {
          return _buildErrorState(provider.errorMessage!);
        }

        if (provider.reportData == null) {
          return const Center(child: Text('No data available'));
        }

        return RefreshIndicator(
          color: const Color(0xFF00BCD4),
          onRefresh: () => provider.loadSalesReport(isRefresh: true),
          child: CustomScrollView(
            slivers: [
              // Period Selector
              SliverToBoxAdapter(child: _buildFilters(provider)),

              // Quick Actions
              SliverToBoxAdapter(child: _buildQuickActions(provider)),

              // Summary Cards
              SliverToBoxAdapter(
                child: _buildKPISummary(provider.reportData!.kpi),
              ),

              // Sales Trend Chart
              SliverToBoxAdapter(
                child: _buildTimeTrendsChart(
                  provider.reportData!.timeTrends,
                  provider,
                ),
              ),

              // Payment Methods & Top Staff
              SliverToBoxAdapter(
                child: _buildPaymentAndStaffSection(
                  provider.reportData!.paymentMethods,
                  provider.reportData!.topStaff,
                ),
              ),

              // Top Products
              SliverToBoxAdapter(
                child: _buildTopProducts(
                  provider.reportData!.topProducts,
                  provider,
                ),
              ),

              // Categories
              SliverToBoxAdapter(
                child: _buildCategoryBreakdown(
                  provider.reportData!.categories,
                  provider,
                ),
              ),

              // Outlet Comparison
              if (provider.reportData!.outletComparison.showComparison)
                SliverToBoxAdapter(
                  child: _buildOutletComparison(
                    provider.reportData!.outletComparison,
                    provider,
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
          Text('Loading report...', style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error) {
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
              'Failed to Load Report',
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
              onPressed: () {
                Provider.of<OwnerSalesReportController>(
                  context,
                  listen: false,
                ).loadSalesReport();
              },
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

  Widget _buildFilters(OwnerSalesReportController provider) {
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
    OwnerSalesReportController provider,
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
    OwnerSalesReportController provider,
  ) {
    bool isSelected = provider.selectedPeriod == 'custom';
    return ActionChip(
      avatar: const Icon(Icons.date_range, size: 16, color: Color(0xFF00838F)),
      label: const Text('Custom Range'),
      backgroundColor: const Color(0xFFE0F2F1),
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
    OwnerSalesReportController provider,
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

  Widget _buildQuickActions(OwnerSalesReportController provider) {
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
                'Aksi Cepat',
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
                  icon: Icons.receipt_long,
                  label: 'Transactions',
                  onTap: () => _navigateToTransactionsList(provider),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.inventory,
                  label: 'Products',
                  onTap: () => _navigateToProductsDetail(provider),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.people,
                  label: 'Staff',
                  onTap: () => _navigateToStaffDetail(provider),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Row(
          //   children: [
          //     // Expanded(
          //     //   child: _buildQuickActionButton(
          //     //     icon: Icons.people,
          //     //     label: 'Staff',
          //     //     onTap: () => _navigateToStaffDetail(provider),
          //     //   ),
          //     // ),
          //     // const SizedBox(width: 12),
          //     // Expanded(
          //     //   child: _buildQuickActionButton(
          //     //     icon: Icons.payment_rounded,
          //     //     label: 'Metode Pembayaran',
          //     //     onTap: () => _navigateToOutletsDetail(provider),
          //     //   ),
          //     // ),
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

  Widget _buildKPISummary(KPIMetrics kpi) {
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
                child: _buildKPICard(
                  'Total Sales',
                  'Rp ${_formatNumber(kpi.totalSales)}',
                  kpi.growth.totalSales,
                  Icons.payments,
                  const Color(0xFF3B82F6),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Gross Profit',
                  'Rp ${_formatNumber(kpi.grossProfit)}',
                  kpi.growth.grossProfit,
                  Icons.trending_up,
                  const Color(0xFF10B981),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildKPICard(
                  'Transactions',
                  kpi.totalTransactions.toString(),
                  kpi.growth.totalTransactions,
                  Icons.receipt_long,
                  const Color(0xFFF59E0B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildKPICard(
                  'Avg Transaction',
                  'Rp ${_formatNumber(kpi.avgTransactionValue)}',
                  kpi.growth.avgTransactionValue,
                  Icons.analytics,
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
    double growth,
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
              if (growth != 0)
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
            value,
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

  Widget _buildTimeTrendsChart(
    List<TimeTrendData> trends,
    OwnerSalesReportController provider,
  ) {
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
              Expanded(
                child: Text(
                  'Sales Trend',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              // Responsive button based on screen width
              if (constraints.maxWidth < 400) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTimeViewButtons(provider, true),
                    const SizedBox(height: 12),
                  ],
                );
              } else {
                return Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [_buildTimeViewButtons(provider, false)],
                );
              }
            },
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              // Dynamic height based on available width
              double chartHeight = constraints.maxWidth > 600 ? 250 : 200;

              return SizedBox(
                height: chartHeight,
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
                          interval: _getBottomInterval(trends.length),
                          getTitlesWidget: (value, meta) {
                            if (value.toInt() >= trends.length || value < 0) {
                              return const SizedBox();
                            }
                            // Skip some labels on small screens
                            if (constraints.maxWidth < 400 &&
                                value.toInt() % 2 != 0) {
                              return const SizedBox();
                            }
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                _formatPeriodLabel(
                                  trends[value.toInt()].period,
                                  provider.timeView,
                                ),
                                style: TextStyle(
                                  fontSize: constraints.maxWidth < 400 ? 9 : 10,
                                  color: const Color(0xFF6B7280),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: constraints.maxWidth < 400 ? 38 : 45,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              _formatCurrency(value),
                              style: TextStyle(
                                fontSize: constraints.maxWidth < 400 ? 9 : 10,
                                color: const Color(0xFF6B7280),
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
                                entry.value.totalSales,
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
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTimeViewButtons(
    OwnerSalesReportController provider,
    bool isColumn,
  ) {
    final buttons = [
      TimeViewButton('Hourly', 'hourly', provider.timeView == 'hourly'),
      TimeViewButton('Daily', 'daily', provider.timeView == 'daily'),
      TimeViewButton('Monthly', 'monthly', provider.timeView == 'monthly'),
    ];

    if (isColumn) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children:
            buttons.map((btn) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: _buildTimeViewButton(
                  btn.label,
                  btn.value,
                  btn.isSelected,
                  provider,
                ),
              );
            }).toList(),
      );
    } else {
      return Wrap(
        spacing: 6,
        children:
            buttons.map((btn) {
              return _buildTimeViewButton(
                btn.label,
                btn.value,
                btn.isSelected,
                provider,
              );
            }).toList(),
      );
    }
  }

  Widget _buildTimeViewButton(
    String label,
    String value,
    bool isSelected,
    OwnerSalesReportController provider,
  ) {
    return InkWell(
      onTap: () => provider.updateTimeView(value),
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00BCD4) : const Color(0xFFE0F2F1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF00838F),
          ),
        ),
      ),
    );
  }

  double _getBottomInterval(int dataLength) {
    if (dataLength <= 7) return 1;
    if (dataLength <= 14) return 2;
    if (dataLength <= 31) return 3;
    return 5;
  }

  Widget _buildPaymentAndStaffSection(
    List<PaymentMethodBreakdown> methods,
    List<StaffPerformance> staff,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _buildPaymentMethodBreakdown(methods),
        ),
        const SizedBox(height: 12),
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: _buildTopStaff(staff),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodBreakdown(List<PaymentMethodBreakdown> methods) {
    if (methods.isEmpty) return const SizedBox();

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
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: const [
              Icon(Icons.payment, color: Color(0xFF00BCD4), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Payment Methods',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1A202C),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...methods
              .take(4)
              .map(
                (method) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Icon(
                        _getPaymentIcon(method.paymentMethod),
                        color: const Color(0xFF00BCD4),
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _formatPaymentMethod(method.paymentMethod),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                                color: Color(0xFF1A202C),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${method.transactionCount} trx',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Rp ${_formatNumber(method.totalSales)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                          color: Color(0xFF00BCD4),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return Icons.money;
      case 'credit_card':
      case 'debit_card':
        return Icons.credit_card;
      case 'e_wallet':
        return Icons.account_balance_wallet;
      case 'bank_transfer':
        return Icons.account_balance;
      default:
        return Icons.payment;
    }
  }

  Widget _buildTopStaff(List<StaffPerformance> staff) {
    if (staff.isEmpty) return const SizedBox();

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
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: const [
              Icon(Icons.emoji_events, color: Color(0xFFF59E0B), size: 18),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Top Staff',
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
          ...staff.take(4).toList().asMap().entries.map((entry) {
            int index = entry.key;
            StaffPerformance staffMember = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: _getRankColor(index),
                    child: Text(
                      '${index + 1}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          staffMember.staffName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: Color(0xFF1A202C),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${staffMember.transactionCount} trx',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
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

  Color _getRankColor(int index) {
    if (index == 0) return const Color(0xFFFFD700); // Gold
    if (index == 1) return const Color(0xFFC0C0C0); // Silver
    if (index == 2) return const Color(0xFFCD7F32); // Bronze
    return const Color(0xFF00BCD4);
  }

  Widget _buildTopProducts(
    List<ProductData> products,
    OwnerSalesReportController provider,
  ) {
    if (products.isEmpty) return const SizedBox();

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.star, color: Color(0xFFF59E0B), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Top Products',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  DropdownButton<String>(
                    value: provider.productFilter,
                    underline: const SizedBox(),
                    isDense: true,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF00838F),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'revenue',
                        child: Text('Revenue'),
                      ),
                      DropdownMenuItem(
                        value: 'quantity',
                        child: Text('Quantity'),
                      ),
                      DropdownMenuItem(value: 'profit', child: Text('Profit')),
                    ],
                    onChanged: (value) {
                      if (value != null) provider.updateProductFilter(value);
                    },
                  ),
                  TextButton(
                    onPressed: () => _navigateToProductsDetail(provider),
                    child: const Text(
                      'View All',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...products.take(5).toList().asMap().entries.map((entry) {
            int rank = entry.key + 1;
            ProductData product = entry.value;
            return _buildProductItem(product, rank);
          }),
        ],
      ),
    );
  }

  Widget _buildProductItem(ProductData product, int rank) {
    Color getRankColor(int rank) {
      if (rank == 1) return const Color(0xFFFFD700);
      if (rank == 2) return const Color(0xFFC0C0C0);
      if (rank == 3) return const Color(0xFFCD7F32);
      return const Color(0xFF00BCD4);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: getRankColor(rank).withOpacity(0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$rank',
                style: TextStyle(
                  color: getRankColor(rank),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  '${product.totalQuantity.toInt()} sold',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Text(
            'Rp ${_formatNumber(product.totalRevenue)}',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: Color(0xFF1A202C),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdown(
    List<CategoryData> categories,
    OwnerSalesReportController provider,
  ) {
    if (categories.isEmpty) return const SizedBox();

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.category, color: Color(0xFF8B5CF6), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Categories',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ],
              ),
              DropdownButton<String>(
                value: provider.categoryFilter,
                underline: const SizedBox(),
                isDense: true,
                style: const TextStyle(fontSize: 11, color: Color(0xFF00838F)),
                items: const [
                  DropdownMenuItem(value: 'revenue', child: Text('Revenue')),
                  DropdownMenuItem(value: 'quantity', child: Text('Quantity')),
                  DropdownMenuItem(value: 'profit', child: Text('Profit')),
                ],
                onChanged: (value) {
                  if (value != null) provider.updateCategoryFilter(value);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...categories
              .take(5)
              .map(
                (category) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: const Color(0xFF8B5CF6),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.categoryName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFF1A202C),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              'Qty: ${category.totalQuantity.toStringAsFixed(0)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Rp ${_formatNumber(category.totalRevenue)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF1A202C),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _buildOutletComparison(
    OutletComparisonData comparison,
    OwnerSalesReportController provider,
  ) {
    if (comparison.outlets.isEmpty) return const SizedBox();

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.store, color: Color(0xFF3B82F6), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Top Outlets',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1A202C),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  DropdownButton<String>(
                    value: provider.outletFilter,
                    underline: const SizedBox(),
                    isDense: true,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF00838F),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'average', child: Text('Avg')),
                      DropdownMenuItem(value: 'sales', child: Text('Sales')),
                      DropdownMenuItem(
                        value: 'transactions',
                        child: Text('Trx'),
                      ),
                      DropdownMenuItem(value: 'profit', child: Text('Profit')),
                    ],
                    onChanged: (value) {
                      if (value != null) provider.updateOutletFilter(value);
                    },
                  ),
                  TextButton(
                    onPressed: () => _navigateToOutletsDetail(provider),
                    child: const Text(
                      'View All',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...comparison.outlets
              .take(5)
              .map(
                (outlet) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.storefront,
                        color: Color(0xFF3B82F6),
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              outlet.outletName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                                color: Color(0xFF1A202C),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${outlet.transactionCount} trx',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        'Rp ${_formatNumber(outlet.totalSales)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                          color: Color(0xFF1A202C),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }

  // Navigation methods
  void _navigateToTransactionsList(OwnerSalesReportController provider) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TransactionHistoryPage()));
  }

  void _navigateToProductsDetail(OwnerSalesReportController provider) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => ProductPerformancePage()));
  }

  void _navigateToStaffDetail(OwnerSalesReportController provider) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CashierPerformancePage()));
  }

  void _navigateToOutletsDetail(OwnerSalesReportController provider) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => PaymentAnalyticsPage()));
  }

  // void _navigateToOutletsDetail(OwnerSalesReportController provider) {
  //   // Navigate to outlets detail page
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     const SnackBar(
  //       content: Text('Navigate to Outlets page'),
  //       backgroundColor: Color(0xFF00BCD4),
  //     ),
  //   );
  // }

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

  String _formatPaymentMethod(String method) {
    return method.replaceAll('_', ' ').toUpperCase();
  }

  String _formatPeriodLabel(String period, String view) {
    try {
      if (view == 'hourly') {
        return DateFormat('HH:mm').format(DateTime.parse(period));
      } else if (view == 'daily') {
        return DateFormat('dd/MM').format(DateTime.parse(period));
      } else {
        return DateFormat('MMM').format(DateTime.parse('$period-01'));
      }
    } catch (e) {
      return period;
    }
  }
}

class TimeViewButton extends StatelessWidget {
  final String label;
  final String value;
  final bool isSelected;
  final ValueChanged<String>? onPressed;

  const TimeViewButton(
    this.label,
    this.value,
    this.isSelected, {
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // Tentukan warna berdasarkan status terpilih
    final buttonColor =
        isSelected
            ? theme
                .colorScheme
                .primary // Warna utama jika aktif
            : theme.colorScheme.surface; // Warna permukaan jika tidak aktif

    final textColor =
        isSelected
            ? theme
                .colorScheme
                .onPrimary // Warna teks di atas warna utama
            : theme.colorScheme.onSurface; // Warna teks di atas warna permukaan

    // Tentukan border (opsional: tambahkan border jika tidak aktif agar terlihat)
    final border =
        isSelected
            ? null
            : Border.all(color: theme.colorScheme.outlineVariant, width: 1.0);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4.0),
      child: InkWell(
        onTap: onPressed == null ? null : () => onPressed!(value),
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          decoration: BoxDecoration(
            color: buttonColor,
            borderRadius: BorderRadius.circular(8),
            border: border,
          ),
          child: Text(
            label,
            style: theme.textTheme.labelLarge?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
