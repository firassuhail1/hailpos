import 'package:flutter/material.dart';
import 'package:pos/controller/promotion_report_controller.dart';
import 'package:pos/models/PromotionReport.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class PromotionReportScreen extends StatefulWidget {
  const PromotionReportScreen({Key? key}) : super(key: key);

  @override
  State<PromotionReportScreen> createState() => _PromotionReportScreenState();
}

class _PromotionReportScreenState extends State<PromotionReportScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  final numberFormat = NumberFormat('#,##0.##', 'id_ID');

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);

    // Load initial data
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PromotionReportController>().fetchReport();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
        'Laporan Promosi',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: const Color(0xFF00BCD4),
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      bottom: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: Colors.white,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorWeight: 3,
        tabs: const [
          Tab(text: 'Overview'),
          Tab(text: 'Perbandingan'),
          Tab(text: 'Per Promosi'),
          Tab(text: 'Top Produk'),
          Tab(text: 'Trend'),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.filter_list, color: Colors.white),
          onPressed: _showFilterDialog,
          tooltip: 'Filter',
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white),
          onPressed: () {
            context.read<PromotionReportController>().fetchReport();
          },
          tooltip: 'Refresh',
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return Consumer<PromotionReportController>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.reportData == null) {
          return _buildLoadingState();
        }

        if (provider.errorMessage != null && provider.reportData == null) {
          return _buildErrorState(provider.errorMessage!);
        }

        if (provider.reportData == null) {
          return _buildEmptyState();
        }

        return TabBarView(
          controller: _tabController,
          children: [
            _buildOverviewTab(provider.reportData!),
            _buildComparisonTab(provider.reportData!),
            _buildPromotionBreakdownTab(provider.reportData!),
            _buildTopProductsTab(provider.reportData!),
            _buildTrendsTab(provider.reportData!),
          ],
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

  Widget _buildErrorState(String error) {
    final bool isOffline =
        error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('NetworkException') ||
        error.contains('ClientException');

    final bool isTimeout =
        error.contains('timeout') || error.contains('TimeoutException');

    final bool isParseError =
        error.contains('type Null') ||
        error.contains('is not a subtype') ||
        error.contains('FormatException');

    final String title;
    final String message;
    final IconData icon;
    final Color iconColor;
    final Color bgColor;

    if (isOffline) {
      title = 'Tidak Ada Koneksi Internet';
      message = 'Periksa koneksi Wi-Fi atau data seluler Anda, lalu coba lagi.';
      icon = Icons.wifi_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else if (isTimeout) {
      title = 'Koneksi Timeout';
      message =
          'Server terlalu lama merespons. Periksa koneksi Anda lalu coba lagi.';
      icon = Icons.timer_off_rounded;
      iconColor = Colors.orange[700]!;
      bgColor = Colors.orange;
    } else if (isParseError) {
      title = 'Data Tidak Valid';
      message =
          'Format data dari server tidak sesuai. Silakan hubungi administrator.';
      icon = Icons.data_object;
      iconColor = Colors.purple[400]!;
      bgColor = Colors.purple;
    } else {
      title = 'Gagal Memuat Laporan';
      message =
          'Terjadi kesalahan pada server. Silakan coba beberapa saat lagi.';
      icon = Icons.cloud_off_rounded;
      iconColor = Colors.red[400]!;
      bgColor = Colors.red;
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
                color: bgColor.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 56, color: iconColor),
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
                    () =>
                        context.read<PromotionReportController>().fetchReport(),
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

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Tidak ada data tersedia',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewTab(PromotionReport data) {
    final overview = data.overview;

    return RefreshIndicator(
      onRefresh: () => context.read<PromotionReportController>().fetchReport(),
      color: const Color(0xFF00BCD4),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Cards - Row 1
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Total Transaksi',
                    value: overview.totalTransactionsWithPromo.toString(),
                    icon: Icons.receipt_long,
                    color: const Color(0xFF3B82F6),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Total Penjualan',
                    value: currencyFormat.format(overview.totalSales),
                    icon: Icons.payments,
                    color: const Color(0xFF10B981),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Summary Cards - Row 2
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Total Diskon',
                    value: currencyFormat.format(overview.totalDiscountGiven),
                    icon: Icons.discount,
                    color: const Color(0xFFF59E0B),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Penjualan Bersih',
                    value: currencyFormat.format(
                      overview.netSalesAfterDiscount,
                    ),
                    icon: Icons.account_balance_wallet,
                    color: const Color(0xFF06B6D4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Summary Cards - Row 3
            Row(
              children: [
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Total Profit',
                    value: currencyFormat.format(overview.totalProfit),
                    icon: Icons.trending_up,
                    color: const Color(0xFF8B5CF6),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildSummaryCard(
                    title: 'Profit Margin',
                    value:
                        '${overview.profitMarginPercentage.toStringAsFixed(1)}%',
                    icon: Icons.percent,
                    color:
                        overview.profitMarginPercentage >= 0
                            ? const Color(0xFF10B981)
                            : const Color(0xFFEF4444),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Analisis Profitabilitas
            _buildAnalysisSection(overview),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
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

  Widget _buildAnalysisSection(OverviewMetrics overview) {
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
            children: [
              Icon(Icons.analytics, color: const Color(0xFF00BCD4), size: 20),
              const SizedBox(width: 8),
              Text(
                'Analisis Profitabilitas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildAnalysisItem(
            'ROI Promosi',
            '${overview.roiPercentage.toStringAsFixed(2)}%',
            overview.roiPercentage >= 0 ? Colors.green : Colors.red,
          ),
          const Divider(height: 24),
          _buildAnalysisItem(
            'Rata-rata Nilai Transaksi',
            currencyFormat.format(overview.avgTransactionValue),
            Colors.black87,
          ),
          const Divider(height: 24),
          _buildAnalysisItem(
            'Rata-rata Diskon/Transaksi',
            currencyFormat.format(overview.avgDiscountPerTransaction),
            Colors.black87,
          ),
        ],
      ),
    );
  }

  Widget _buildAnalysisItem(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonTab(PromotionReport data) {
    final comparison = data.comparison;

    return RefreshIndicator(
      onRefresh: () => context.read<PromotionReportController>().fetchReport(),
      color: const Color(0xFF00BCD4),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perbandingan: Dengan vs Tanpa Promosi',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 16),

            // Comparison Charts
            _buildComparisonCharts(comparison),
            const SizedBox(height: 16),

            // With Promotion Card
            _buildComparisonCard(
              title: 'Dengan Promosi',
              icon: Icons.local_offer,
              color: const Color(0xFF10B981),
              data: comparison.withPromotion,
              showDiscount: true,
            ),
            const SizedBox(height: 16),

            // Without Promotion Card
            _buildComparisonCard(
              title: 'Tanpa Promosi',
              icon: Icons.block,
              color: Colors.grey,
              data: comparison.withoutPromotion,
              showDiscount: false,
            ),
            const SizedBox(height: 16),

            // Difference Card
            _buildDifferenceCard(comparison.difference),
          ],
        ),
      ),
    );
  }

  Widget _buildComparisonCharts(dynamic comparison) {
    // Safely convert to double
    final withPromoTxCount =
        (comparison.withPromotion.transactionCount ?? 0).toDouble();
    final withoutPromoTxCount =
        (comparison.withoutPromotion.transactionCount ?? 0).toDouble();
    final totalTxCount = withPromoTxCount + withoutPromoTxCount;

    final withPromoSales =
        (comparison.withPromotion.totalSales ?? 0).toDouble();
    final withoutPromoSales =
        (comparison.withoutPromotion.totalSales ?? 0).toDouble();
    final totalSales = withPromoSales + withoutPromoSales;

    final withPromoAvg =
        (comparison.withPromotion.avgTransactionValue ?? 0).toDouble();
    final withoutPromoAvg =
        (comparison.withoutPromotion.avgTransactionValue ?? 0).toDouble();
    final totalAvg = withPromoAvg + withoutPromoAvg;

    final withPromoMargin =
        (comparison.withPromotion.profitMarginPercentage ?? 0).toDouble();
    final withoutPromoMargin =
        (comparison.withoutPromotion.profitMarginPercentage ?? 0).toDouble();

    return Column(
      children: [
        // Transaction Comparison Chart
        Container(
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
                children: [
                  const Icon(
                    Icons.bar_chart,
                    color: Color(0xFF00BCD4),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Perbandingan Transaksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildComparisonBar(
                'Dengan Promosi',
                withPromoTxCount,
                const Color(0xFF10B981),
                totalTxCount,
              ),
              const SizedBox(height: 12),
              _buildComparisonBar(
                'Tanpa Promosi',
                withoutPromoTxCount,
                Colors.grey,
                totalTxCount,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Sales Comparison Chart
        Container(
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
                children: [
                  const Icon(
                    Icons.attach_money,
                    color: Color(0xFF00BCD4),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Perbandingan Penjualan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildComparisonBar(
                'Dengan Promosi',
                withPromoSales,
                const Color(0xFF10B981),
                totalSales,
                isCurrency: true,
              ),
              const SizedBox(height: 12),
              _buildComparisonBar(
                'Tanpa Promosi',
                withoutPromoSales,
                Colors.grey,
                totalSales,
                isCurrency: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Average Transaction Comparison Chart
        Container(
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
                children: [
                  const Icon(
                    Icons.analytics,
                    color: Color(0xFF00BCD4),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Perbandingan Rata-rata Transaksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildComparisonBar(
                'Dengan Promosi',
                withPromoAvg,
                const Color(0xFF10B981),
                totalAvg,
                isCurrency: true,
              ),
              const SizedBox(height: 12),
              _buildComparisonBar(
                'Tanpa Promosi',
                withoutPromoAvg,
                Colors.grey,
                totalAvg,
                isCurrency: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Profit Margin Comparison Chart
        Container(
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
                children: [
                  const Icon(Icons.percent, color: Color(0xFF00BCD4), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'Perbandingan Profit Margin',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildComparisonBar(
                'Dengan Promosi',
                withPromoMargin,
                const Color(0xFF10B981),
                100.0, // Max 100%
                isPercentage: true,
              ),
              const SizedBox(height: 12),
              _buildComparisonBar(
                'Tanpa Promosi',
                withoutPromoMargin,
                Colors.grey,
                100.0, // Max 100%
                isPercentage: true,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonBar(
    String label,
    double value,
    Color color,
    double total, {
    bool isCurrency = false,
    bool isPercentage = false,
  }) {
    final percentage = total > 0 ? (value / total * 100) : 0.0;
    String displayValue;

    if (isPercentage) {
      displayValue = '${value.toStringAsFixed(1)}%';
    } else if (isCurrency) {
      displayValue = currencyFormat.format(value);
    } else {
      displayValue = value.toInt().toString();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            Text(
              displayValue,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Stack(
          children: [
            Container(
              height: 24,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            FractionallySizedBox(
              widthFactor:
                  isPercentage
                      ? (value / 100).clamp(0.0, 1.0)
                      : (percentage / 100).clamp(0.0, 1.0),
              child: Container(
                height: 24,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(6),
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.8)],
                  ),
                ),
                child: Center(
                  child: Text(
                    isPercentage
                        ? '${value.toStringAsFixed(1)}%'
                        : '${percentage.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildComparisonCard({
    required String title,
    required IconData icon,
    required Color color,
    required dynamic data,
    required bool showDiscount,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            'Jumlah Transaksi',
            data.transactionCount.toString(),
            Colors.black87,
          ),
          const Divider(height: 20),
          _buildDetailRow(
            'Total Penjualan',
            currencyFormat.format(data.totalSales),
            Colors.black87,
          ),
          if (showDiscount) ...[
            const Divider(height: 20),
            _buildDetailRow(
              'Total Diskon',
              currencyFormat.format(data.totalDiscount ?? 0),
              Colors.black87,
            ),
            const Divider(height: 20),
            _buildDetailRow(
              'Penjualan Bersih',
              currencyFormat.format(data.netSales ?? 0),
              Colors.black87,
            ),
          ],
          const Divider(height: 20),
          _buildDetailRow(
            'Rata-rata Transaksi',
            currencyFormat.format(data.avgTransactionValue),
            Colors.black87,
          ),
          const Divider(height: 20),
          _buildDetailRow(
            'Profit Margin',
            '${data.profitMarginPercentage.toStringAsFixed(2)}%',
            data.profitMarginPercentage >= 0 ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildDifferenceCard(dynamic difference) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF3B82F6).withOpacity(0.3),
          width: 2,
        ),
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
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.compare_arrows,
                  color: Color(0xFF3B82F6),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Selisih',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3B82F6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildDetailRow(
            'Selisih Transaksi',
            '${difference.transactionCount > 0 ? '+' : ''}${difference.transactionCount}',
            difference.transactionCount >= 0 ? Colors.green : Colors.red,
          ),
          const Divider(height: 20),
          _buildDetailRow(
            'Selisih Avg Transaksi',
            '${difference.avgTransactionValue > 0 ? '+' : ''}${currencyFormat.format(difference.avgTransactionValue)}',
            difference.avgTransactionValue >= 0 ? Colors.green : Colors.red,
          ),
          const Divider(height: 20),
          _buildDetailRow(
            'Selisih Profit Margin',
            '${difference.profitMarginPercentage > 0 ? '+' : ''}${difference.profitMarginPercentage.toStringAsFixed(2)}%',
            difference.profitMarginPercentage >= 0 ? Colors.green : Colors.red,
          ),
        ],
      ),
    );
  }

  Widget _buildPromotionBreakdownTab(PromotionReport data) {
    return RefreshIndicator(
      onRefresh: () => context.read<PromotionReportController>().fetchReport(),
      color: const Color(0xFF00BCD4),
      child:
          data.promotionBreakdown.isEmpty
              ? _buildEmptyListState('Tidak ada data promosi')
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: data.promotionBreakdown.length,
                itemBuilder: (context, index) {
                  final promo = data.promotionBreakdown[index];
                  return _buildPromotionCard(promo, index);
                },
              ),
    );
  }

  Widget _buildPromotionCard(dynamic promo, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF00BCD4).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: Color(0xFF00BCD4),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ),
        title: Text(
          promo.promotionName,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Text(
          promo.promotionCode,
          style: TextStyle(color: Colors.grey[600], fontSize: 13),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow(
                  'Tipe Promosi',
                  promo.promotionType,
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Tipe Diskon',
                  promo.discountType,
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Digunakan',
                  '${promo.usageCount}x',
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Total Penjualan',
                  currencyFormat.format(promo.totalSales),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Total Diskon',
                  currencyFormat.format(promo.totalDiscount),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Penjualan Bersih',
                  currencyFormat.format(promo.netSales),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Total Profit',
                  currencyFormat.format(promo.totalProfit),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Profit Margin',
                  '${promo.profitMarginPercentage.toStringAsFixed(2)}%',
                  promo.profitMarginPercentage >= 0 ? Colors.green : Colors.red,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'ROI',
                  '${promo.roiPercentage.toStringAsFixed(2)}%',
                  promo.roiPercentage >= 0 ? Colors.green : Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProductsTab(PromotionReport data) {
    return RefreshIndicator(
      onRefresh: () => context.read<PromotionReportController>().fetchReport(),
      color: const Color(0xFF00BCD4),
      child:
          data.topProducts.isEmpty
              ? _buildEmptyListState('Tidak ada data produk')
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: data.topProducts.length,
                itemBuilder: (context, index) {
                  final product = data.topProducts[index];
                  return _buildProductCard(product, index);
                },
              ),
    );
  }

  Widget _buildProductCard(dynamic product, int rank) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: _getColorForRank(rank).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                '${rank + 1}',
                style: TextStyle(
                  color: _getColorForRank(rank),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.productName,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                if (product.variantName != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Varian: ${product.variantName}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.shopping_cart,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${numberFormat.format(product.totalQtySold)} terjual',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    const SizedBox(width: 12),
                    Icon(Icons.attach_money, size: 14, color: Colors.grey[600]),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        currencyFormat.format(product.netSales),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey[800],
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: (product.profitMarginPercentage >= 0
                            ? Colors.green
                            : Colors.red)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Profit: ${product.profitMarginPercentage.toStringAsFixed(1)}%',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color:
                          product.profitMarginPercentage >= 0
                              ? Colors.green
                              : Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTrendsTab(PromotionReport data) {
    return RefreshIndicator(
      onRefresh: () => context.read<PromotionReportController>().fetchReport(),
      color: const Color(0xFF00BCD4),
      child:
          data.dailyTrends.isEmpty
              ? _buildEmptyListState('Tidak ada data trend')
              : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: data.dailyTrends.length,
                itemBuilder: (context, index) {
                  final trend = data.dailyTrends[index];
                  return _buildTrendCard(trend);
                },
              ),
    );
  }

  Widget _buildTrendCard(dynamic trend) {
    final date = DateTime.parse(trend.date);
    final dateStr = DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(date);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ExpansionTile(
        title: Text(
          dateStr,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${trend.transactionCount} transaksi • ${currencyFormat.format(trend.netSales)}',
            style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDetailRow(
                  'Jumlah Transaksi',
                  trend.transactionCount.toString(),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Total Item',
                  numberFormat.format(trend.totalItems),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Total Penjualan',
                  currencyFormat.format(trend.totalSales),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Total Diskon',
                  currencyFormat.format(trend.totalDiscount),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Penjualan Bersih',
                  currencyFormat.format(trend.netSales),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Total Profit',
                  currencyFormat.format(trend.totalProfit),
                  Colors.black87,
                ),
                const Divider(height: 20),
                _buildDetailRow(
                  'Profit Margin',
                  '${trend.profitMarginPercentage.toStringAsFixed(2)}%',
                  trend.profitMarginPercentage >= 0 ? Colors.green : Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyListState(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(message, style: TextStyle(color: Colors.grey[600])),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, Color valueColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 14))),
        const SizedBox(width: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  Color _getColorForRank(int rank) {
    if (rank == 0) return const Color(0xFFFFD700); // Gold
    if (rank == 1) return const Color(0xFFC0C0C0); // Silver
    if (rank == 2) return const Color(0xFFCD7F32); // Bronze
    return const Color(0xFF00BCD4);
  }

  void _showFilterDialog() {
    showDialog(context: context, builder: (context) => const FilterDialog());
  }
}

class FilterDialog extends StatefulWidget {
  const FilterDialog({Key? key}) : super(key: key);

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late String _selectedPeriod;
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    final provider = context.read<PromotionReportController>();
    _selectedPeriod = provider.selectedPeriod;
    _startDate = provider.startDate;
    _endDate = provider.endDate;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PromotionReportController>();

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: const [
          Icon(Icons.filter_list, color: Color(0xFF00BCD4)),
          SizedBox(width: 12),
          Text('Filter Laporan'),
        ],
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Periode:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedPeriod,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
              ),
              items:
                  provider.periodOptions
                      .map(
                        (option) => DropdownMenuItem(
                          value: option['value'],
                          child: Text(option['label']!),
                        ),
                      )
                      .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedPeriod = value!;
                  if (value != 'custom') {
                    _startDate = null;
                    _endDate = null;
                  }
                });
              },
            ),
            if (_selectedPeriod == 'custom') ...[
              const SizedBox(height: 16),
              const Text(
                'Tanggal Mulai:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final now = DateTime.now();

                  final date = await showDatePicker(
                    context: context,
                    initialDate:
                        _startDate != null && _startDate!.isAfter(now)
                            ? now
                            : (_startDate ?? now), // ✅ clamp ke now
                    firstDate: DateTime(2020),
                    lastDate: now,
                  );
                  if (date != null) {
                    setState(() => _startDate = date);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _startDate != null
                            ? DateFormat('dd MMM yyyy').format(_startDate!)
                            : 'Pilih tanggal',
                        style: TextStyle(
                          color:
                              _startDate != null
                                  ? Colors.black87
                                  : Colors.grey[600],
                        ),
                      ),
                      const Icon(Icons.calendar_today, size: 20),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Tanggal Akhir:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: () async {
                  final now = DateTime.now();

                  final date = await showDatePicker(
                    context: context,
                    initialDate:
                        _endDate != null && _endDate!.isAfter(now)
                            ? now
                            : (_endDate ?? now), // ✅ clamp ke now
                    firstDate: _startDate ?? DateTime(2020),
                    lastDate: now,
                  );
                  if (date != null) {
                    setState(() => _endDate = date);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _endDate != null
                            ? DateFormat('dd MMM yyyy').format(_endDate!)
                            : 'Pilih tanggal',
                        style: TextStyle(
                          color:
                              _endDate != null
                                  ? Colors.black87
                                  : Colors.grey[600],
                        ),
                      ),
                      const Icon(Icons.calendar_today, size: 20),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            provider.clearFilters();
            Navigator.pop(context);
            provider.fetchReport();
          },
          child: Text('Reset', style: TextStyle(color: Colors.grey[700])),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
        ),
        ElevatedButton(
          onPressed: () {
            provider.setPeriod(_selectedPeriod);
            if (_selectedPeriod == 'custom') {
              provider.setDateRange(_startDate, _endDate);
            }
            Navigator.pop(context);
            provider.fetchReport();
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00BCD4),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Terapkan'),
        ),
      ],
    );
  }
}
