import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:pos/models/CashierSessionReport.dart';
import 'package:pos/pages/common_widgets/cashier_session_report/cashmovement_detail_page.dart';
import 'package:pos/pages/karyawan/screens/transaction/cashier_session_transaction_report_page.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:pos/controller/cashier_session_report_controller.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/print/shift_management_receipt_generator.dart';
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';
import 'package:pos/utils/secure_storage.dart';

class CashierSessionReportDetailPage extends StatefulWidget {
  final int sessionId;
  final String? localSessionId;
  final int? outletId;

  const CashierSessionReportDetailPage({
    Key? key,
    required this.sessionId,
    this.localSessionId,
    this.outletId,
  }) : super(key: key);

  @override
  State<CashierSessionReportDetailPage> createState() =>
      _CashierSessionReportDetailPageState();
}

class _CashierSessionReportDetailPageState
    extends State<CashierSessionReportDetailPage> {
  final currencyFormat = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  CashierSessionItem? cashierSession;
  bool _isPrinting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDetail();
    });
  }

  Future<void> _loadDetail() async {
    final controller = context.read<CashierSessionReportController>();

    controller.setOutletId(widget.outletId ?? 1);

    await controller.getSessionDetail(
      widget.sessionId,
      localId: widget.localSessionId,
    );

    // Jika data berhasil di-load (dari server atau lokal), update state lokal
    if (controller.selectedSessionDetail != null) {
      setState(() {
        cashierSession = controller.sessions.firstWhereOrNull(
          (element) => element.id == widget.sessionId,
        );
      });
    } else if (!mounted) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text(
          'Detail Sesi Kasir',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          // Print Button
          IconButton(
            icon:
                _isPrinting
                    ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Icon(Icons.print),
            onPressed: _isPrinting ? null : _printShiftManagement,
            tooltip: 'Print Shift Management',
          ),
        ],
      ),
      body: Consumer<CashierSessionReportController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.errorMessage != null) {
            return _buildErrorView(controller);
          }

          if (controller.selectedSessionDetail == null) {
            return const Center(child: Text('Data tidak tersedia'));
          }

          final detail = controller.selectedSessionDetail!;

          return RefreshIndicator(
            onRefresh: _loadDetail,
            color: Colors.cyan,
            backgroundColor: Colors.white,
            strokeWidth: 3.0,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeaderSection(detail),
                  const SizedBox(height: 16),
                  _buildCashSummarySection(detail),
                  const SizedBox(height: 16),
                  _buildSalesSummarySection(detail),
                  const SizedBox(height: 16),
                  _buildCashMovementsSection(detail),
                  const SizedBox(height: 16),
                  _buildConclusion(detail),
                  if (detail.cashSummary.cashDifference != 0)
                    _buildAdjustButton(detail),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ===== PRINT SHIFT MANAGEMENT METHOD =====
  Future<void> _printShiftManagement() async {
    final controller = context.read<CashierSessionReportController>();
    final salesController = context.read<SalesReportController>();
    final detail = controller.selectedSessionDetail;

    if (detail == null) {
      _showMessage('Data sesi tidak tersedia', isError: true);
      return;
    }

    setState(() => _isPrinting = true);

    try {
      // Check printer connection
      final bool isConnected = await PrintBluetoothThermal.connectionStatus;

      if (!isConnected) {
        _showMessage(
          'Printer belum terhubung. Silakan hubungkan printer terlebih dahulu.',
          isError: true,
        );
        setState(() => _isPrinting = false);
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => PengaturanPrinter()));
        return;
      }

      // Show loading dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      CircularProgressIndicator(color: Colors.cyan),
                      SizedBox(height: 16),
                      Text('Mencetak struk shift management...'),
                      SizedBox(height: 8),
                      Text(
                        'Mohon tunggu, sedang memuat data transaksi',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
      );

      // Get outlet data
      final services = MainServices();
      final outlet = await services.getOutlet();

      if (outlet == null) {
        Navigator.pop(context); // close loading
        throw Exception('Data outlet tidak ditemukan');
      }

      // Get printer width from storage
      final widthStr = await storage.read(key: 'printer_width');
      final printerWidth = int.tryParse(widthStr ?? '') ?? 58;

      // Generate receipt bytes (this will fetch all transaction details)
      final bytes = await generateShiftManagementReceiptBytes(
        detail,
        outlet,
        printerWidth,
        salesController,
        widget.sessionId,
        widget.localSessionId,
      );

      Navigator.pop(context); // close loading

      // Print
      final result = await PrintBluetoothThermal.writeBytes(bytes);

      if (result) {
        _showMessage('Struk shift management berhasil dicetak!');
      } else {
        _showMessage('Gagal mencetak struk', isError: true);
      }
    } catch (e) {
      // Close loading if still open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      _showMessage('Gagal mencetak: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isPrinting = false);
    }
  }

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Widget _buildHeaderSection(CashierSessionDetail detail) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.cyan[700],
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          CircleAvatar(
            radius: 35,
            backgroundColor: Colors.white,
            backgroundImage:
                detail.cashier.image != null
                    ? NetworkImage(detail.cashier.image!)
                    : null,
            child:
                detail.cashier.image == null
                    ? Icon(Icons.person, size: 35, color: Colors.cyan[700])
                    : null,
          ),
          const SizedBox(height: 12),
          Text(
            detail.cashier.name,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          Text(
            detail.cashier.phone,
            style: TextStyle(fontSize: 13, color: Colors.cyan[100]),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.cyan[50]),
                const SizedBox(width: 8),
                // Text(
                //   '${DateFormat('HH:mm').format(DateTime.parse(detail.shiftInfo.startTime))} - ${detail.shiftInfo.endTime != null ? DateFormat('HH:mm').format(DateTime.parse(detail.shiftInfo.endTime!)) : 'Sekarang'}',
                //   style: const TextStyle(
                //     color: Colors.white,
                //     fontWeight: FontWeight.w600,
                //   ),
                // ),
                Text(
                  '${_safeFormatTime(detail.shiftInfo.startTime)} - ${detail.shiftInfo.endTime != null ? _safeFormatTime(detail.shiftInfo.endTime!) : 'Sekarang'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${detail.shiftInfo.durationText})',
                  style: TextStyle(color: Colors.cyan[100], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCashSummarySection(CashierSessionDetail detail) {
    final cashSummary = detail.cashSummary;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Ringkasan Kas'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildCashRow('Modal Awal', cashSummary.startingCash),
                _buildCashRow(
                  'Kas Masuk',
                  cashSummary.totalCashIn,
                  color: Colors.green,
                ),
                _buildCashRow(
                  'Kas Keluar',
                  cashSummary.totalCashOut,
                  color: Colors.red,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSalesSummarySection(CashierSessionDetail detail) {
    final salesSummary = detail.salesSummary;

    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (_) => CashierSessionTransactionPage(
                  outletId: widget.outletId,
                  cashierSessionId: widget.sessionId,
                  cashierSessionLocalId: widget.localSessionId,
                  isOpen: cashierSession?.status == "open" ? true : false,
                  sessionDate: cashierSession?.shiftDate ?? "",
                ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Ringkasan Penjualan'),
                Text('Lihat detail'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.receipt,
                            size: 18,
                            color: Colors.grey[600],
                          ),
                          const SizedBox(width: 8),
                          const Text('Total Transaksi'),
                        ],
                      ),
                      Text(
                        '${salesSummary.totalTransactions} transaksi',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  if (cashierSession?.status == 'open')
                    Container(
                      child: Center(
                        child: Text(
                          "Sesi kasir masih terbuka, pencatatan rekonsiliasi akan dilakukan setelah sesi kasir ditutup.",
                        ),
                      ),
                    ),
                  _buildPaymentMethodRow(
                    'Cash',
                    salesSummary.cash,
                    Icons.payments,
                    Colors.green,
                  ),
                  _buildPaymentMethodRow(
                    'QRIS',
                    salesSummary.qris,
                    Icons.qr_code_scanner,
                    Colors.blue,
                  ),
                  _buildPaymentMethodRow(
                    'Transfer Bank',
                    salesSummary.transferBank,
                    Icons.account_balance,
                    Colors.orange,
                  ),
                  _buildPaymentMethodRow(
                    'E-Wallet',
                    salesSummary.eWallet,
                    Icons.wallet,
                    Colors.purple,
                  ),
                  _buildPaymentMethodRow(
                    'Gerai',
                    salesSummary.gerai,
                    Icons.store,
                    Colors.teal,
                  ),
                  const Divider(height: 24),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.cyan[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'TOTAL PENJUALAN',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          currencyFormat.format(salesSummary.totalSales),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.cyan[700],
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
      ),
    );
  }

  Widget _buildCashMovementsSection(CashierSessionDetail detail) {
    final movements = detail.cashMovements;

    if (movements.isEmpty) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (_) => CashMovementDetailPage(
                  cashMovements: detail.cashMovements,
                  sessionDate: detail.createdAt,
                ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildSectionTitle('Pergerakan Kas'),
                Text('Lihat detail'),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                children:
                    movements.map((movement) {
                      final isIn = movement.type == 'in';
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isIn ? Colors.green[50] : Colors.red[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                isIn
                                    ? Icons.arrow_downward
                                    : Icons.arrow_upward,
                                size: 16,
                                color:
                                    isIn ? Colors.green[700] : Colors.red[700],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    movement.description,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '${movement.userName} • ${DateFormat('HH:mm').format(DateTime.parse(movement.createdAt))}',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              currencyFormat.format(movement.amount),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    isIn ? Colors.green[700] : Colors.red[700],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConclusion(CashierSessionDetail detail) {
    final cashSummary = detail.cashSummary;
    final hasDifference = cashSummary.cashDifference != 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSectionTitle('Ringkasan Kas'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                _buildCashRow(
                  'Kas Akhir (Sistem)',
                  cashSummary.endingCashExpected,
                  isBold: true,
                ),
                _buildCashRow(
                  'Kas Akhir (Aktual)',
                  cashSummary.endingCashActual,
                  isBold: true,
                ),
                if (hasDifference) ...[
                  const Divider(height: 24),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          cashSummary.cashDifference > 0
                              ? Colors.green[50]
                              : Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              cashSummary.cashDifference > 0
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              color:
                                  cashSummary.cashDifference > 0
                                      ? Colors.green[700]
                                      : Colors.red[700],
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Selisih',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    cashSummary.cashDifference > 0
                                        ? Colors.green[700]
                                        : Colors.red[700],
                              ),
                            ),
                          ],
                        ),
                        Text(
                          currencyFormat.format(cashSummary.cashDifference),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color:
                                cashSummary.cashDifference > 0
                                    ? Colors.green[700]
                                    : Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAdjustButton(detail) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showAdjustDialog(detail),
          icon: const Icon(Icons.edit),
          label: const Text('Koreksi Selisih Kas'),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange[600],
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    );
  }

  Widget _buildCashRow(
    String label,
    double amount, {
    bool isBold = false,
    Color? color,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 14,
            ),
          ),
          Text(
            currencyFormat.format(amount),
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: color ?? Colors.black87,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodRow(
    String label,
    double amount,
    IconData icon,
    Color color,
  ) {
    if (amount == 0) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 8),
              Text(label, style: const TextStyle(fontSize: 13)),
            ],
          ),
          Text(
            currencyFormat.format(amount),
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView(CashierSessionReportController controller) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.75,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon container dengan gradient
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      colors: [
                        Colors.red.shade50,
                        Colors.orange.shade50,
                      ],
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.red.withOpacity(0.15),
                        blurRadius: 24,
                        spreadRadius: 4,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.cloud_off_rounded,
                        size: 56,
                        color: Colors.red.shade300,
                      ),
                      Positioned(
                        bottom: 20,
                        right: 20,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade400,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(
                            Icons.wifi_off_rounded,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Judul
                const Text(
                  'Tidak Ada Koneksi',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                    letterSpacing: -0.3,
                  ),
                ),

                const SizedBox(height: 10),

                // Deskripsi
                Text(
                  'Gagal menghubungkan ke server.\nMohon periksa koneksi internet Anda, lalu coba lagi.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.6,
                  ),
                ),

                const SizedBox(height: 32),

                // Tombol coba lagi
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _loadDetail,
                    icon: const Icon(Icons.refresh_rounded, size: 20),
                    label: const Text(
                      'Coba Lagi',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      elevation: 0,
                      shadowColor: Colors.transparent,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Tombol gunakan data lokal (jika ada)
                if (controller.selectedSessionDetail != null)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Clear error dan tampilkan data lokal
                        setState(() {});
                      },
                      icon: Icon(
                        Icons.storage_rounded,
                        size: 18,
                        color: Colors.grey[700],
                      ),
                      label: Text(
                        'Gunakan Data Tersimpan',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: Colors.grey[700],
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(color: Colors.grey[300]!),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAdjustDialog(detail) {
    final controller = context.read<CashierSessionReportController>();
    final amountController = TextEditingController();
    final reasonController = TextEditingController();

    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('Koreksi Selisih Kas'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Selisih saat ini: ${currencyFormat.format(detail.cashSummary.cashDifference)}',
                  style: TextStyle(
                    color: Colors.red[700],
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                    ),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Jumlah Kas Akhir yang Benar',
                    border: OutlineInputBorder(),
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Alasan Koreksi',
                    border: OutlineInputBorder(),
                    hintText: 'Contoh: Ada uang yang tertinggal di laci',
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () async {
                  if (amountController.text.isEmpty ||
                      reasonController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Semua field harus diisi')),
                    );
                    return;
                  }

                  final amount = double.tryParse(
                    amountController.text.replaceAll('.', ''),
                  );
                  if (amount == null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Jumlah tidak valid')),
                    );
                    return;
                  }

                  final success = await controller.adjustCashDifference(
                    sessionId: widget.sessionId,
                    correctEndingAmount: amount,
                    adjustmentReason: reasonController.text,
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          success
                              ? 'Selisih kas berhasil dikoreksi'
                              : controller.errorMessage ??
                                  'Gagal melakukan koreksi',
                        ),
                        backgroundColor: success ? Colors.green : Colors.red,
                      ),
                    );
                  }

                  Navigator.pop(context);
                },
                child: const Text('Simpan'),
              ),
            ],
          ),
    );
  }

  String _safeFormatTime(String dateStr) {
    try {
      if (dateStr.isEmpty) return "--:--";
      // DateTime.parse butuh format ISO (2026-01-31T...)
      return DateFormat('HH:mm').format(DateTime.parse(dateStr));
    } catch (e) {
      print("Error parsing date: $dateStr");
      return "--:--"; // Fallback jika format tetap salah
    }
  }
}
