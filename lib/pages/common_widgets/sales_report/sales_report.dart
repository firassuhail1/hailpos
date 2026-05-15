import 'package:flutter/material.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/pages/common_widgets/cashier_session_report/cashier_session_report.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/pages/common_widgets/sales_report/promotions.dart';
import 'package:pos/pages/common_widgets/sales_report/sales_by_cashier.dart';
import 'package:pos/pages/common_widgets/sales_report/sales_by_category.dart';
import 'package:pos/pages/common_widgets/sales_report/sales_by_payment_method.dart';
import 'package:pos/pages/common_widgets/sales_report/top_products.dart';
import 'package:pos/pages/common_widgets/sales_report/widgets/chart_card_widget.dart';
import 'package:pos/pages/common_widgets/sales_report/widgets/hourly_sales_trend_widget.dart';
import 'package:pos/pages/common_widgets/transaction_report/transaction_report.dart';
import 'package:pos/widgets/filters/period_selector_widget.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class SalesReportPage extends StatefulWidget {
  const SalesReportPage({Key? key}) : super(key: key);

  @override
  State<SalesReportPage> createState() => _SalesReportPageState();
}

class _SalesReportPageState extends State<SalesReportPage> {
  late SalesReportController controller;

  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller = context.read<SalesReportController>();
      if (controller.startDate == null) _setDefaultPeriod();
      controller.loadDashboard();
    });
  }

  void _setDefaultPeriod() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    controller.setDateRange(
      DateFormat('yyyy-MM-dd').format(today),
      DateFormat('yyyy-MM-dd').format(today),
    );
  }

  Future<void> _onPeriodChanged(
    String period, {
    String? start,
    String? end,
  }) async {
    final controller = context.read<SalesReportController>();
    controller.setPeriod(period);
    if (period == 'custom' && start != null && end != null) {
      controller.setDateRange(start, end);
    } else {
      final now = DateTime.now();
      DateTime startDate;
      DateTime endDate = now;

      switch (period) {
        case 'today':
          startDate = now;
          break;
        case 'yesterday':
          startDate = now.subtract(Duration(days: 1));
          endDate = startDate;
          break;
        case 'this_week':
          startDate = now.subtract(Duration(days: now.weekday - 1));
          break;
        case 'last_week':
          endDate = now.subtract(Duration(days: now.weekday));
          startDate = endDate.subtract(Duration(days: 6));
          break;
        case 'this_month':
          startDate = DateTime(now.year, now.month, 1);
          break;
        case 'last_month':
          startDate = DateTime(now.year, now.month - 1, 1);
          endDate = DateTime(now.year, now.month, 0);
          break;
        default:
          startDate = DateTime(now.year, now.month, 1);
      }

      controller.setDateRange(
        DateFormat('yyyy-MM-dd').format(startDate),
        DateFormat('yyyy-MM-dd').format(endDate),
      );
    }
    await controller.loadDashboard(
      period: period,
      startDate: start,
      endDate: end,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: CommonDrawer(currentRoute: 'sales_report'),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Laporan Penjualan',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list, color: Colors.white),
          onPressed: _showFilterDialog,
          tooltip: 'Filter',
        ),
        IconButton(
          icon: const Icon(Icons.download, color: Colors.white),
          onPressed: _showExportDialog,
          tooltip: 'Export',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<SalesReportController>(
      builder: (context, controller, child) {
        // ✅ Pakai isDashboardLoading, bukan isLoading
        if (controller.isDashboardLoading && controller.dashboardData == null) {
          return _buildLoadingState();
        }

        // ✅ Pakai dashboardError, bukan error
        if (controller.dashboardError != null &&
            controller.dashboardData == null) {
          return _buildErrorState(controller.dashboardError!);
        }

        print('controller dashboard error : ${controller.dashboardError}');
        print('controller dashboard data : ${controller.dashboardData}');

        return RefreshIndicator(
          onRefresh: () => controller.loadDashboard(),
          color: const Color(0xFF00BCD4),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PeriodSelector(
                    currentPeriod: controller.currentPeriod,
                    onPeriodChanged: _onPeriodChanged,
                  ),
                ),
              ),
              SliverToBoxAdapter(child: _buildQuickActions()),
              // ✅ Banner offline muncul di atas konten jika refresh gagal
              if (controller.dashboardError != null &&
                  controller.dashboardData != null)
                SliverToBoxAdapter(
                  child: _buildOfflineBanner(controller.dashboardError!),
                ),

              if (controller.dashboardData != null) ...[
                SliverToBoxAdapter(
                  child: _buildSummarySection(
                    controller.dashboardData!.summary,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildSalesChart(
                    controller.dashboardData!.summary.currentPeriod,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildPaymentBreakdown(
                    controller.dashboardData!.paymentBreakdown,
                  ),
                ),
                SliverToBoxAdapter(
                  child: HourlySalesTrendWidget(
                    hourlyData: controller.dashboardData!.hourlyTrend,
                  ),
                ),
                SliverToBoxAdapter(
                  child: _buildTopProducts(
                    controller.dashboardData!.topProducts,
                  ),
                ),
              ],
              SliverPadding(padding: EdgeInsets.only(bottom: 80)),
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
          Text('Memuat laporan...', style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  // ✅ Error state profesional — tidak tampilkan pesan teknis
  Widget _buildErrorState(String error) {
    // Deteksi jenis error tanpa expose detail teknis
    final bool isOffline =
        error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('NetworkException') ||
        error.contains('ClientException');

    final bool isTimeout =
        error.contains('timeout') || error.contains('TimeoutException');

    final String title;
    final String message;
    final IconData icon;
    final Color color;

    if (isOffline) {
      title = 'Tidak Ada Koneksi';
      message = 'Periksa koneksi internet Anda, lalu coba lagi.';
      icon = Icons.wifi_off_rounded;
      color = Colors.orange;
    } else if (isTimeout) {
      title = 'Koneksi Timeout';
      message =
          'Server terlalu lama merespons. Periksa koneksi Anda dan coba lagi.';
      icon = Icons.timer_off_rounded;
      color = Colors.orange;
    } else {
      title = 'Gagal Memuat Data';
      message =
          'Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.';
      icon = Icons.cloud_off_rounded;
      color = Colors.red;
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: color.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: color),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
                height: 1.5,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed:
                    () => context.read<SalesReportController>().loadDashboard(),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Coba Lagi'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00BCD4),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flash_on, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Aksi Cepat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.receipt_long,
                  label: 'Transaksi',
                  onTap: () => _navigateToTransactionList(context),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.inventory,
                  label: 'Produk',
                  onTap: () => _navigateToProductReport(context),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.people,
                  label: 'Kasir',
                  onTap: () => _navigateToCashierReport(context),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.people,
                  label: 'Promosi',
                  onTap: () => _navigateToPromotionReport(context),
                ),
              ),
            ],
          ),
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
      color: Color(0xFF00BCD4).withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: Color(0xFF00BCD4), size: 24),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF00BCD4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySection(SalesSummary summary) {
    final current = summary.currentPeriod;
    final growth = summary.growth;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Total Penjualan',
                  value: _currencyFormat.format(current.totalSales),
                  growth: growth.salesGrowth,
                  icon: Icons.payments,
                  color: Color(0xFF3B82F6),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Laba Kotor',
                  value: _currencyFormat.format(current.totalProfit),
                  subtitle: '${current.profitMargin.toStringAsFixed(1)}%',
                  icon: Icons.trending_up,
                  color: Color(0xFF10B981),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Transaksi',
                  value: current.totalTransactions.toString(),
                  growth: growth.transactionGrowth,
                  icon: Icons.receipt_long,
                  color: Color(0xFFF59E0B),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Rata-rata',
                  value: _currencyFormat.format(current.avgTransactionValue),
                  subtitle: 'per transaksi',
                  icon: Icons.analytics,
                  color: Color(0xFF8B5CF6),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    String? subtitle,
    double? growth,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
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
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              if (growth != null)
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                      SizedBox(width: 2),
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
          SizedBox(height: 12),
          Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
          SizedBox(height: 4),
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
            SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(fontSize: 10, color: Colors.grey[500]),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSalesChart(PeriodData data) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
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
                children: [
                  Icon(Icons.bar_chart, color: Color(0xFF00BCD4), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Performa Penjualan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 16),
          SizedBox(
            height: 200,
            child: ChartCard(
              labels: ['Penjualan', 'HPP', 'Laba'],
              values: [data.totalSales, data.totalCost, data.totalProfit],
              colors: [Color(0xFF3B82F6), Color(0xFFEF4444), Color(0xFF10B981)],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentBreakdown(List<dynamic> payments) {
    if (payments.isEmpty) return SizedBox.shrink();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.payment, color: Color(0xFF00BCD4), size: 20),
              SizedBox(width: 8),
              Text(
                'Metode Pembayaran',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...payments.map((payment) => _buildPaymentItem(payment)),
        ],
      ),
    );
  }

  Widget _buildPaymentItem(dynamic payment) {
    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Color(0xFF00BCD4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getPaymentIcon(payment.paymentMethod),
              color: Color(0xFF00BCD4),
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  payment.paymentLabel,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                SizedBox(height: 2),
                Text(
                  _currencyFormat.format(payment.totalSales),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Color(0xFF00BCD4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${payment.percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                color: Color(0xFF00BCD4),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProducts(List<dynamic> products) {
    if (products.isEmpty) return SizedBox.shrink();

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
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
                children: [
                  Icon(Icons.star, color: Color(0xFFF59E0B), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Produk Terlaris',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: () => _navigateToProductReport(context),
                child: Text('Lihat Semua', style: TextStyle(fontSize: 12)),
              ),
            ],
          ),
          SizedBox(height: 12),
          ...products.take(5).map((product) {
            final index = products.indexOf(product);
            return _buildProductItem(product, index + 1);
          }),
        ],
      ),
    );
  }

  Widget _buildProductItem(dynamic product, int rank) {
    Color getRankColor(int rank) {
      if (rank == 1) return Color(0xFFFFD700);
      if (rank == 2) return Color(0xFFC0C0C0);
      if (rank == 3) return Color(0xFFCD7F32);
      return Color(0xFF00BCD4);
    }

    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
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
                  fontSize: 16,
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 2),
                Text(
                  '${product.totalQuantity.toInt()} terjual',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            _currencyFormat.format(product.totalRevenue),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner(String error) {
    final bool isOffline =
        error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('NetworkException') ||
        error.contains('ClientException');

    final bool isTimeout =
        error.contains('timeout') || error.contains('TimeoutException');

    final String title;
    final String message;
    final IconData icon;

    if (isOffline) {
      title = 'Tidak Ada Koneksi Internet';
      message =
          'Data yang ditampilkan adalah data terakhir yang berhasil dimuat. Periksa koneksi Anda lalu tarik ke bawah untuk memperbarui.';
      icon = Icons.wifi_off_rounded;
    } else if (isTimeout) {
      title = 'Koneksi Timeout';
      message =
          'Server tidak merespons. Data yang ditampilkan mungkin belum terbaru. Tarik ke bawah untuk mencoba lagi.';
      icon = Icons.timer_off_rounded;
    } else {
      title = 'Gagal Memperbarui Data';
      message =
          'Terjadi kesalahan saat memperbarui. Data yang ditampilkan adalah data terakhir yang tersedia.';
      icon = Icons.sync_problem_rounded;
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.orange[700], size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange[800],
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.orange[700],
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap:
                      () =>
                          context.read<SalesReportController>().loadDashboard(),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        size: 14,
                        color: Colors.orange[800],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Perbarui Sekarang',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.orange[800],
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'e_wallet':
        return Icons.wallet;
      case 'qris':
        return Icons.qr_code;
      default:
        return Icons.payment;
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.filter_list, color: Color(0xFF00BCD4)),
                SizedBox(width: 12),
                Text('Filter Laporan'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildFilterOption(
                  icon: Icons.person,
                  title: 'Berdasarkan Kasir',
                  onTap: () async {
                    Navigator.of(context).pop();
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SalesByCashierPage()),
                    );
                  },
                ),
                _buildFilterOption(
                  icon: Icons.category,
                  title: 'Berdasarkan Kategori',
                  onTap: () async {
                    Navigator.of(context).pop();
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SalesByCategoryPage()),
                    );
                  },
                ),
                _buildFilterOption(
                  icon: Icons.payment,
                  title: 'Berdasarkan Metode Bayar',
                  onTap: () async {
                    Navigator.of(context).pop();
                    await Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => SalesByPaymentPage()),
                    );
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF00BCD4),
                ),
                child: Text('Terapkan', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
    );
  }

  Widget _buildFilterOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Color(0xFF00BCD4)),
      title: Text(title),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  void _showExportDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.download, color: Color(0xFF00BCD4)),
                SizedBox(width: 12),
                Text('Export Laporan'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildExportOption(
                  icon: Icons.picture_as_pdf,
                  title: 'PDF',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(context);
                    _exportReport('pdf');
                  },
                ),
                _buildExportOption(
                  icon: Icons.table_chart,
                  title: 'Excel',
                  color: Colors.green,
                  onTap: () {
                    Navigator.pop(context);
                    _exportReport('excel');
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
            ],
          ),
    );
  }

  Widget _buildExportOption({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w600)),
      trailing: Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Future<void> _exportReport(String format) async {
    final controller = context.read<SalesReportController>();

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 16),
              Text('Mengexport laporan...'),
            ],
          ),
          backgroundColor: Color(0xFF00BCD4),
          duration: Duration(seconds: 2),
        ),
      );

      await controller.exportReport(
        startDate: controller.startDate!,
        endDate: controller.endDate!,
        format: format,
        reportType: 'transactions',
        context: context,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Gagal mengexport laporan')),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToTransactionList(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TransactionReportPage()));
  }

  void _navigateToProductReport(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => TopProductsPage()));
  }

  void _navigateToCashierReport(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => CashierSessionReportPage()));
  }

  void _navigateToPromotionReport(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => PromotionReportScreen()));
  }
}
