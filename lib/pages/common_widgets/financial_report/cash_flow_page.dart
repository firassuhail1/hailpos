import 'package:flutter/material.dart';
import 'package:pos/controller/financial_report_controller.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class CashFlowPage extends StatelessWidget {
  const CashFlowPage({Key? key}) : super(key: key);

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
        title: const Text('Laporan Arus Kas'),
        elevation: 0,
        backgroundColor: const Color(0xFF00ACC1),
        foregroundColor: Colors.white,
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
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF00ACC1)),
            );
          }

          if (controller.cashFlow == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Data tidak tersedia',
                    style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          final cf = controller.cashFlow!;

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header Period Card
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
                          '${DateFormat('dd MMM yyyy', 'id_ID').format(cf.period.startDate)} - ${DateFormat('dd MMM yyyy', 'id_ID').format(cf.period.endDate)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Summary Card - Floating
                Transform.translate(
                  offset: const Offset(0, -12),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.06),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          _buildSummaryItem(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Saldo Awal (Semua Akun)',
                            amount: cf.summary.beginningCashBalance,
                            format: currencyFormat,
                            color: Colors.grey[700]!,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Divider(color: Colors.grey[300]),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Icon(
                                    cf.summary.netCashFlow >= 0
                                        ? Icons.trending_up
                                        : Icons.trending_down,
                                    size: 20,
                                    color:
                                        cf.summary.netCashFlow >= 0
                                            ? const Color(0xFF00ACC1)
                                            : Colors.red[400],
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: Colors.grey[300]),
                                ),
                              ],
                            ),
                          ),
                          _buildSummaryItem(
                            icon: Icons.swap_vert,
                            label: 'Perubahan Kas Bersih',
                            amount: cf.summary.netCashFlow,
                            format: currencyFormat,
                            color:
                                cf.summary.netCashFlow >= 0
                                    ? const Color(0xFF00ACC1)
                                    : Colors.red[400]!,
                            isHighlight: true,
                          ),
                          const SizedBox(height: 20),
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: const Color(0xFF00ACC1).withOpacity(0.08),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: _buildSummaryItem(
                              icon: Icons.account_balance_wallet,
                              label: 'Saldo Akhir (Total)',
                              amount: cf.summary.endingCashBalance,
                              format: currencyFormat,
                              color: const Color(0xFF00ACC1),
                              isFinal: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // Detail Sections
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rincian Arus Kas',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // AKTIVITAS OPERASIONAL
                      _buildActivitySection(
                        icon: Icons.business_center,
                        title: 'Aktivitas Operasional',
                        subtitle: 'Kas dari kegiatan usaha sehari-hari',
                        color: const Color(0xFF00ACC1),
                        children: [
                          // PENERIMAAN
                          if (_hasInflows(cf.operatingActivities)) ...[
                            _buildSubheader('Penerimaan dari Penjualan'),
                            if (cf.operatingActivities.cashFromSales != null &&
                                cf.operatingActivities.cashFromSales! > 0)
                              _buildPaymentMethodItem(
                                icon: Icons.payments,
                                label: 'Cash (Tunai)',
                                amount: cf.operatingActivities.cashFromSales!,
                                format: currencyFormat,
                                isInflow: true,
                              ),
                            if (cf.operatingActivities.cashFromQRIS != null &&
                                cf.operatingActivities.cashFromQRIS! > 0)
                              _buildPaymentMethodItem(
                                icon: Icons.qr_code_scanner,
                                label: 'QRIS',
                                amount: cf.operatingActivities.cashFromQRIS!,
                                format: currencyFormat,
                                isInflow: true,
                              ),

                            if (cf.operatingActivities.cashFromTransferBank !=
                                    null &&
                                cf.operatingActivities.cashFromTransferBank! >
                                    0)
                              _buildPaymentMethodItem(
                                icon: Icons.account_balance,
                                label: 'Transfer Bank',
                                amount:
                                    cf
                                        .operatingActivities
                                        .cashFromTransferBank!,
                                format: currencyFormat,
                                isInflow: true,
                              ),
                            if (cf.operatingActivities.cashFromCredit != null &&
                                cf.operatingActivities.cashFromCredit! > 0)
                              _buildPaymentMethodItem(
                                icon: Icons.wallet,
                                label: 'Credit',
                                amount: cf.operatingActivities.cashFromCredit!,
                                format: currencyFormat,
                                isInflow: true,
                              ),
                            if (cf.operatingActivities.cashFromOpenNota !=
                                    null &&
                                cf.operatingActivities.cashFromOpenNota! > 0)
                              _buildPaymentMethodItem(
                                icon: Icons.wallet,
                                label: 'Open Nota',
                                amount:
                                    cf.operatingActivities.cashFromOpenNota!,
                                format: currencyFormat,
                                isInflow: true,
                              ),
                            const SizedBox(height: 8),
                          ],

                          // PENGELUARAN
                          if (_hasOutflows(cf.operatingActivities)) ...[
                            _buildSubheader('Pengeluaran Operasional'),
                            if (cf.operatingActivities.cashForExpenses !=
                                    null &&
                                cf.operatingActivities.cashForExpenses! > 0)
                              _buildPaymentMethodItem(
                                icon: Icons.payments,
                                label: 'Cash (Tunai)',
                                amount: cf.operatingActivities.cashForExpenses!,
                                format: currencyFormat,
                                isOutflow: true,
                              ),
                            if (cf.operatingActivities.qrisForExpenses !=
                                    null &&
                                cf.operatingActivities.qrisForExpenses! > 0)
                              _buildPaymentMethodItem(
                                icon: Icons.qr_code_scanner,
                                label: 'QRIS',
                                amount: cf.operatingActivities.qrisForExpenses!,
                                format: currencyFormat,
                                isOutflow: true,
                              ),

                            if (cf
                                        .operatingActivities
                                        .transferBankForExpenses !=
                                    null &&
                                cf
                                        .operatingActivities
                                        .transferBankForExpenses! >
                                    0)
                              _buildPaymentMethodItem(
                                icon: Icons.account_balance,
                                label: 'Transfer Bank',
                                amount:
                                    cf
                                        .operatingActivities
                                        .transferBankForExpenses!,
                                format: currencyFormat,
                                isOutflow: true,
                              ),
                            const SizedBox(height: 8),
                          ],
                          const SizedBox(height: 8),
                          const Divider(height: 2),
                          const SizedBox(height: 16),
                          _buildTotalRow(
                            'Total Kas dari Operasional',
                            cf.operatingActivities.netOperatingCashFlow,
                            currencyFormat,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // AKTIVITAS INVESTASI
                      _buildActivitySection(
                        icon: Icons.trending_up,
                        title: 'Aktivitas Investasi',
                        subtitle: 'Kas dari pembelian atau penjualan aset',
                        color: const Color(0xFF26C6DA),
                        children: [
                          if (cf.investingActivities.netInvestingCashFlow ==
                                  0 ||
                              cf.investingActivities.netInvestingCashFlow ==
                                  null)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: Text(
                                  'Tidak ada transaksi investasi',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[500],
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            )
                          else
                            _buildTotalRow(
                              'Total Kas dari Investasi',
                              cf.investingActivities.netInvestingCashFlow ?? 0,
                              currencyFormat,
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // AKTIVITAS PENDANAAN
                      _buildActivitySection(
                        icon: Icons.account_balance,
                        title: 'Aktivitas Pendanaan',
                        subtitle: 'Kas dari penambahan atau pengurangan modal',
                        color: const Color(0xFF00BCD4),
                        children: [
                          if (cf.financingActivities.cashIn != null &&
                              cf.financingActivities.cashIn! > 0)
                            _buildFlowItem(
                              label: 'Penerimaan Dana',
                              description: 'Setoran modal, deposit masuk',
                              amount: cf.financingActivities.cashIn!,
                              format: currencyFormat,
                              isInflow: true,
                            ),
                          if (cf.financingActivities.cashOut != null &&
                              cf.financingActivities.cashOut! > 0)
                            _buildFlowItem(
                              label: 'Pengeluaran Dana',
                              description: 'Penarikan modal, transfer keluar',
                              amount: cf.financingActivities.cashOut!,
                              format: currencyFormat,
                              isOutflow: true,
                            ),
                          if ((cf.financingActivities.cashIn ?? 0) > 0 ||
                              (cf.financingActivities.cashOut ?? 0) > 0)
                            const SizedBox(height: 8),
                          _buildTotalRow(
                            'Total Kas dari Pendanaan',
                            cf.financingActivities.netFinancingCashFlow ?? 0,
                            currencyFormat,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool _hasInflows(dynamic activities) {
    return (activities.cashFromSales ?? 0) > 0 ||
        (activities.cashFromQRIS ?? 0) > 0 ||
        (activities.cashFromTransferBank ?? 0) > 0 ||
        (activities.cashFromCredit ?? 0) > 0 ||
        (activities.cashFromOpenNota ?? 0) > 0;
  }

  bool _hasOutflows(dynamic activities) {
    return (activities.cashForExpenses ?? 0) > 0 ||
        (activities.qrisForExpenses ?? 0) > 0 ||
        (activities.transferBankForExpenses ?? 0) > 0;
  }

  Widget _buildSubheader(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodItem({
    required IconData icon,
    required String label,
    required double amount,
    required NumberFormat format,
    bool isInflow = false,
    bool isOutflow = false,
  }) {
    final color =
        isInflow
            ? const Color(0xFF00ACC1)
            : isOutflow
            ? Colors.red[400]!
            : Colors.grey[700]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
          ),
          Icon(
            isInflow ? Icons.arrow_downward : Icons.arrow_upward,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            format.format(amount),
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem({
    required IconData icon,
    required String label,
    required double amount,
    required NumberFormat format,
    required Color color,
    bool isHighlight = false,
    bool isFinal = false,
  }) {
    return Row(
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: isFinal ? 13 : 12,
                  color: Colors.grey[600],
                  fontWeight: isFinal ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                format.format(amount),
                style: TextStyle(
                  fontSize:
                      isFinal
                          ? 20
                          : isHighlight
                          ? 18
                          : 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActivitySection({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.06),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 20),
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
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: children,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFlowItem({
    required String label,
    required String description,
    required double amount,
    required NumberFormat format,
    bool isInflow = false,
    bool isOutflow = false,
  }) {
    final color =
        isInflow
            ? const Color(0xFF00ACC1)
            : isOutflow
            ? Colors.red[400]!
            : Colors.grey[700]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Icon(
              isInflow
                  ? Icons.arrow_downward
                  : isOutflow
                  ? Icons.arrow_upward
                  : Icons.horizontal_rule,
              color: color,
              size: 16,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  description,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            format.format(amount),
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(String label, double amount, NumberFormat format) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF00ACC1).withOpacity(0.06),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            flex: 2,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.functions, size: 16, color: Colors.grey[700]),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Text(
              format.format(amount),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: amount >= 0 ? const Color(0xFF00ACC1) : Colors.red[400],
              ),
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
        reportType: 'cash_flow',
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
