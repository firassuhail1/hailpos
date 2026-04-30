import 'package:flutter/material.dart';
import 'package:pos/controller/financial_report_controller.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class ProfitLossPage extends StatelessWidget {
  const ProfitLossPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Laporan Laba Rugi', style: TextStyle()),
        backgroundColor: const Color(0xFF00ACC1),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.download, color: Colors.white),
            onPressed: () => _showExportDialog(context),
            tooltip: 'Export',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Consumer<FinancialReportController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return Center(
              child: CircularProgressIndicator(color: Colors.cyan[700]),
            );
          }

          if (controller.profitLoss == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    'Data tidak tersedia',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final pl = controller.profitLoss!;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header Period Section
                Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(color: Color(0xFF00ACC1)),
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.calendar_month,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Periode Laporan',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.only(left: 4),
                        child: Text(
                          '${DateFormat('dd MMM yyyy').format(pl.period.startDate)} - ${DateFormat('dd MMM yyyy').format(pl.period.endDate)}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Transform.translate(
                  offset: const Offset(0, -29),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        // Net Profit Card - Hero Section
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.cyan.withOpacity(0.1),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color:
                                          pl.netProfit >= 0
                                              ? Colors.cyan[50]
                                              : Colors.red[50],
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      pl.netProfit >= 0
                                          ? Icons.trending_up
                                          : Icons.trending_down,
                                      color:
                                          pl.netProfit >= 0
                                              ? Colors.cyan[700]
                                              : Colors.red[700],
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Laba Bersih',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[600],
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          currencyFormat.format(pl.netProfit),
                                          style: TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color:
                                                pl.netProfit >= 0
                                                    ? Colors.cyan[700]
                                                    : Colors.red[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.percent,
                                          size: 16,
                                          color: Colors.grey[600],
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Margin Laba Bersih',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey[700],
                                          ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      '${pl.netProfitMargin.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        color:
                                            pl.netProfit >= 0
                                                ? Colors.cyan[700]
                                                : Colors.red[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 20),

                        // Revenue Section
                        _buildSection(
                          context: context,
                          icon: Icons.account_balance_wallet,
                          title: 'Pendapatan',
                          subtitle: 'Total penjualan dalam periode ini',
                          children: [
                            _buildInfoRow(
                              'Penjualan Kotor',
                              'Total semua transaksi penjualan',
                              pl.revenue.grossSales,
                              currencyFormat,
                              Colors.cyan[700]!,
                            ),
                            const SizedBox(height: 6),
                            _buildInfoRow(
                              'Diskon',
                              'Total diskon yang diberikan',
                              pl.revenue.discount,
                              currencyFormat,
                              Colors.red[700]!,
                              isNegative: true,
                            ),
                            const Divider(height: 24),
                            _buildTotalRow(
                              'Penjualan Bersih',
                              pl.revenue.netSales,
                              currencyFormat,
                              Colors.cyan[700]!,
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // COGS & Gross Profit Section
                        _buildSection(
                          context: context,
                          icon: Icons.inventory_2,
                          title: 'Harga Pokok & Laba Kotor',
                          subtitle: 'Biaya produk dan margin kotor',
                          children: [
                            _buildInfoRow(
                              'Harga Pokok Penjualan (HPP)',
                              'Total biaya barang yang terjual',
                              pl.costOfGoodsSold,
                              currencyFormat,
                              Colors.red[700]!,
                              isNegative: true,
                            ),
                            const Divider(height: 24),
                            _buildTotalRow(
                              'Laba Kotor',
                              pl.grossProfit,
                              currencyFormat,
                              Colors.cyan[700]!,
                            ),
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.cyan[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    size: 16,
                                    color: Colors.cyan[700],
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Margin Laba Kotor: ${pl.grossProfitMargin.toStringAsFixed(1)}%',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.cyan[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),

                        // Operating Expenses Section
                        _buildSection(
                          context: context,
                          icon: Icons.receipt,
                          title: 'Beban Operasional',
                          subtitle: 'Biaya untuk menjalankan bisnis',
                          children: [
                            ...pl.operatingExpenses.byCategory.map((expense) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: _buildInfoRow(
                                  expense.categoryName,
                                  'Beban ${expense.categoryName.toLowerCase()}',
                                  expense.amount,
                                  currencyFormat,
                                  Colors.red[700]!,
                                  isNegative: true,
                                ),
                              );
                            }).toList(),
                            const Divider(height: 24),
                            _buildTotalRow(
                              'Total Beban Operasional',
                              pl.operatingExpenses.total,
                              currencyFormat,
                              Colors.red[700]!,
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSection({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.cyan[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, size: 20, color: Colors.cyan[700]),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan[900],
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 12, color: Colors.cyan[700]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Section Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    String label,
    String description,
    double amount,
    NumberFormat format,
    Color color, {
    bool isNegative = false,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Text(
          '${isNegative ? '-' : ''}${format.format(amount.abs())}',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildTotalRow(
    String label,
    double amount,
    NumberFormat format,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          Text(
            format.format(amount),
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (dialogContext) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(Icons.download, color: Colors.cyan[700]),
                const SizedBox(width: 12),
                const Text('Export Laporan'),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildExportOption(
                  context: context,
                  icon: Icons.picture_as_pdf,
                  title: 'PDF',
                  color: Colors.red,
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _exportReport(context, 'pdf');
                  },
                ),
                _buildExportOption(
                  context: context,
                  icon: Icons.table_chart,
                  title: 'Excel',
                  color: Colors.green,
                  onTap: () {
                    Navigator.pop(dialogContext);
                    _exportReport(context, 'excel');
                  },
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
            ],
          ),
    );
  }

  Widget _buildExportOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 24),
      ),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    );
  }

  Future<void> _exportReport(BuildContext context, String format) async {
    final controller = Provider.of<FinancialReportController>(
      context,
      listen: false,
    );

    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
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
          backgroundColor: Color(0xFF00ACC1),
          duration: Duration(seconds: 2),
        ),
      );

      await controller.exportReport(
        startDate: controller.startDate!,
        endDate: controller.endDate!,
        format: format,
        reportType: 'profit_loss',
        context: context,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text('Gagal export: $e')),
            ],
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
