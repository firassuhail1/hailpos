import 'package:flutter/material.dart';
import 'package:pos/controller/financial_report_controller.dart';
import 'package:pos/models/AccountBalances.dart';
import 'package:pos/models/FinancialReport.dart';
import 'package:pos/pages/common_widgets/drawer/common_drawer.dart';
import 'package:pos/pages/common_widgets/financial_report/cash_flow_page.dart';
import 'package:pos/pages/common_widgets/financial_report/profit_loss_page.dart';
import 'package:pos/widgets/filters/period_selector_widget.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class FinancialReportPage extends StatefulWidget {
  const FinancialReportPage({Key? key}) : super(key: key);

  @override
  State<FinancialReportPage> createState() => _FinancialReportPageState();
}

class _FinancialReportPageState extends State<FinancialReportPage> {
  late FinancialReportController _controller;
  final _currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static const Color primaryColor = Color(0xFF00BCD4);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller = context.read<FinancialReportController>();
      if (_controller.startDate == null) _setDefaultPeriod();
      _loadData();
    });
  }

  void _setDefaultPeriod() {
    final now = DateTime.now();
    final today = DateTime(
      now.year,
      now.month,
      now.day,
    ); // Menghilangkan komponen waktu (jam, menit, detik)

    _controller.setDateRange(
      // Start Date: Hari ini
      DateFormat('yyyy-MM-dd').format(today),
      // End Date: Hari ini
      DateFormat('yyyy-MM-dd').format(today),
    );
  }

  Future<void> _loadData() async {
    await _controller.loadAllFinancialData(
      startDate: _controller.startDate,
      endDate: _controller.endDate,
    );
  }

  Future<void> _onPeriodChanged(
    String period, {
    String? start,
    String? end,
  }) async {
    final controller = context.read<FinancialReportController>();
    controller.setPeriod(period);

    if (period == 'custom' && start != null && end != null) {
      _controller.setDateRange(start, end);
    } else {
      // Handle other predefined periods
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

      _controller.setDateRange(
        DateFormat('yyyy-MM-dd').format(startDate),
        DateFormat('yyyy-MM-dd').format(endDate),
      );
    }
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      drawer: CommonDrawer(currentRoute: 'financial_report'),
      appBar: _buildAppBar(),
      body: _buildBody(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        'Laporan Keuangan',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: primaryColor,
      elevation: 0,
      iconTheme: const IconThemeData(color: Colors.white),
      actions: [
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
    return Consumer<FinancialReportController>(
      builder: (context, controller, child) {
        if (controller.isLoading && controller.financialSummary == null) {
          return _buildLoadingState();
        }

        if (controller.error != null && controller.financialSummary == null) {
          return _buildErrorState(controller.error!);
        }

        return RefreshIndicator(
          onRefresh: _loadData,
          color: Colors.cyan,
          backgroundColor: Colors.white, // Background spinner
          strokeWidth: 3.0,
          child: CustomScrollView(
            slivers: [
              // Period Selector
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PeriodSelector(
                    currentPeriod: controller.currentPeriod,
                    onPeriodChanged: _onPeriodChanged,
                  ),
                ),
              ),

              // Quick Actions
              SliverToBoxAdapter(child: _buildQuickActions()),

              // Summary Cards
              if (controller.financialSummary != null) ...[
                SliverToBoxAdapter(
                  child: _buildSummarySection(controller.financialSummary!),
                ),

                // Financial Health Indicator
                SliverToBoxAdapter(
                  child: _buildFinancialHealthIndicator(
                    controller.financialSummary!,
                  ),
                ),

                // Account Balances
                if (controller.accountBalances != null)
                  SliverToBoxAdapter(
                    child: _buildAccountBalances(controller.accountBalances!),
                  ),

                // Detail Reports Menu
                SliverToBoxAdapter(child: _buildDetailReportsMenu()),
              ],

              // Bottom padding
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
          const CircularProgressIndicator(color: primaryColor),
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
                onPressed: () => _loadData,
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
              Icon(Icons.flash_on, color: primaryColor, size: 20),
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
                  icon: Icons.assessment,
                  label: 'Laba Rugi',
                  color: Color(0xFF8B5CF6),
                  onTap: _navigateToProfitLoss,
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionButton(
                  icon: Icons.water_drop,
                  label: 'Arus Kas',
                  color: Color(0xFF06B6D4),
                  onTap: _navigateToCashFlow,
                ),
              ),
              // SizedBox(width: 12),
              // Expanded(
              //   child: _buildQuickActionButton(
              //     icon: Icons.account_balance_wallet,
              //     label: 'Neraca',
              //     color: Color(0xFF10B981),
              //     onTap: () => _showComingSoon('Neraca'),
              //   ),
              // ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Icon(icon, color: color, size: 24),
              SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummarySection(FinancialSummary summary) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Keuangan',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          SizedBox(height: 12),

          // Row 1: Pendapatan & Pengeluaran
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Total Pendapatan',
                  value: _currencyFormat.format(summary.revenue.totalRevenue),
                  icon: Icons.trending_up,
                  color: Color(0xFF3B82F6),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Total Pengeluaran',
                  value: _currencyFormat.format(summary.expenses.totalExpenses),
                  icon: Icons.trending_down,
                  color: Color(0xFFEF4444),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),

          // Row 2: Laba Kotor & Laba Bersih
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  title: 'Laba Kotor',
                  value: _currencyFormat.format(summary.revenue.grossProfit),
                  icon: Icons.show_chart,
                  color: Color(0xFF10B981),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  title: 'Laba Bersih',
                  value: _currencyFormat.format(summary.profit.netProfit),
                  subtitle:
                      '${summary.profit.netProfitMargin.toStringAsFixed(1)}% margin',
                  icon: Icons.account_balance_wallet,
                  color:
                      summary.profit.netProfit >= 0
                          ? Color(0xFF10B981)
                          : Color(0xFFEF4444),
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
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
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

  Widget _buildFinancialHealthIndicator(FinancialSummary summary) {
    final profitMargin = summary.profit.netProfitMargin;
    Color healthColor;
    String healthStatus;
    IconData healthIcon;

    if (profitMargin >= 20) {
      healthColor = Color(0xFF10B981);
      healthStatus = 'Sangat Baik';
      healthIcon = Icons.sentiment_very_satisfied;
    } else if (profitMargin >= 10) {
      healthColor = Color(0xFF3B82F6);
      healthStatus = 'Baik';
      healthIcon = Icons.sentiment_satisfied;
    } else if (profitMargin >= 0) {
      healthColor = Color(0xFFF59E0B);
      healthStatus = 'Cukup';
      healthIcon = Icons.sentiment_neutral;
    } else {
      healthColor = Color(0xFFEF4444);
      healthStatus = 'Perlu Perhatian';
      healthIcon = Icons.sentiment_dissatisfied;
    }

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
              Icon(Icons.favorite, color: healthColor, size: 20),
              SizedBox(width: 8),
              Text(
                'Kesehatan Keuangan',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: healthColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: healthColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: healthColor.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(healthIcon, color: healthColor, size: 32),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        healthStatus,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: healthColor,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Margin laba: ${profitMargin.toStringAsFixed(1)}%',
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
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

  Widget _buildAccountBalances(AccountBalancesWithSum balances) {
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
                  Icon(
                    Icons.account_balance_wallet,
                    color: primaryColor,
                    size: 20,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Saldo Akun',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Total: ${_currencyFormat.format(balances.totalBalance)}',
                  style: TextStyle(
                    color: primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...balances.accounts.map((account) {
            return _buildAccountItem(account);
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildAccountItem(AccountBalances account) {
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
              color: _getAccountColor(
                account.accountType.name,
              ).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              _getAccountIcon(account.accountType.name),
              color: _getAccountColor(account.accountType.name),
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.accountName,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                SizedBox(height: 2),
                Text(
                  _getAccountTypeLabel(account.accountType.name),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            _currencyFormat.format(account.currentBalance),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color:
                  account.currentBalance >= 0
                      ? Color(0xFF10B981)
                      : Color(0xFFEF4444),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailReportsMenu() {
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
              Icon(Icons.description, color: primaryColor, size: 20),
              SizedBox(width: 8),
              Text(
                'Laporan Detail',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          _buildDetailReportItem(
            icon: Icons.assessment,
            title: 'Laporan Laba Rugi',
            subtitle: 'Lihat detail pendapatan dan pengeluaran',
            color: Color(0xFF8B5CF6),
            onTap: _navigateToProfitLoss,
          ),
          SizedBox(height: 8),
          _buildDetailReportItem(
            icon: Icons.water_drop,
            title: 'Laporan Arus Kas',
            subtitle: 'Lihat detail aliran kas masuk dan keluar',
            color: Color(0xFF06B6D4),
            onTap: _navigateToCashFlow,
          ),
          // SizedBox(height: 8),
          // _buildDetailReportItem(
          //   icon: Icons.account_balance,
          //   title: 'Neraca Keuangan',
          //   subtitle: 'Lihat aset, kewajiban, dan modal',
          //   color: Color(0xFF10B981),
          //   onTap: () => _showComingSoon('Neraca Keuangan'),
          // ),
        ],
      ),
    );
  }

  Widget _buildDetailReportItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getAccountIcon(String type) {
    switch (type) {
      case 'cash':
        return Icons.money;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'e-wallet':
        return Icons.wallet;
      case 'qris_static':
        return Icons.qr_code;
      case 'qris_dynamic':
        return Icons.qr_code;
      default:
        return Icons.account_balance_wallet;
    }
  }

  Color _getAccountColor(String type) {
    switch (type) {
      case 'cash':
        return Color(0xFF10B981);
      case 'bank_transfer':
        return Color(0xFF3B82F6);
      case 'e-wallet':
        return Color(0xFF8B5CF6);
      case 'qris_static':
        return Color(0xFFF59E0B);
      case 'qris_dynamic':
        return Color(0xFFF59E0B);
      default:
        return Colors.grey;
    }
  }

  String _getAccountTypeLabel(String type) {
    switch (type) {
      case 'cash':
        return 'Tunai';
      case 'bank_transfer':
        return 'Bank';
      case 'e-wallet':
        return 'E-Wallet';
      case 'qris':
        return 'QRIS';
      case 'qris_static':
        return 'QRIS';
      case 'qris_dynamic':
        return 'QRIS';
      default:
        return type;
    }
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
                Icon(Icons.download, color: primaryColor),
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
    final scaffoldMessenger = ScaffoldMessenger.of(context); // ← simpan dulu
    final ctrl = _controller;

    try {
      scaffoldMessenger.showSnackBar(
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
          backgroundColor: primaryColor,
          duration: Duration(seconds: 2),
        ),
      );

      await ctrl.exportReport(
        startDate: _controller.startDate!,
        endDate: _controller.endDate!,
        format: format,
        reportType: 'financial_summary',
        context: context,
      );

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Row(
      //       children: [
      //         Icon(Icons.check_circle, color: Colors.white),
      //         SizedBox(width: 12),
      //         Text('Laporan berhasil diexport'),
      //       ],
      //     ),
      //     backgroundColor: Colors.green,
      //   ),
      // );
    } catch (e) {
      scaffoldMessenger.showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Gagal export: $e')),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _navigateToProfitLoss() async {
    await _controller.loadProfitLoss(
      startDate: _controller.startDate,
      endDate: _controller.endDate,
    );

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const ProfitLossPage()),
    );
  }

  void _navigateToCashFlow() async {
    await _controller.loadCashFlow(
      startDate: _controller.startDate,
      endDate: _controller.endDate,
    );

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CashFlowPage()),
    );
  }

  // void _showComingSoon(String feature) {
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text('$feature (Coming Soon)'),
  //       backgroundColor: primaryColor,
  //     ),
  //   );
  // }
}
