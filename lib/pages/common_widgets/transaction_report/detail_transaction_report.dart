import 'package:flutter/material.dart';
import 'package:pos/controller/sales_report_controller.dart';
import 'package:pos/models/Refund.dart';
import 'package:pos/models/SalesReport.dart';
import 'package:pos/pages/karyawan/screens/transaction/widgets/refund_form_widget.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/print/transaction_receipt_generator.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class TransactionDetailPage extends StatefulWidget {
  final int transactionId;
  final String? transactionCode;

  const TransactionDetailPage({
    Key? key,
    required this.transactionId,
    this.transactionCode,
  }) : super(key: key);

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SalesReportController>().loadTransactionDetail(
        widget.transactionId,
        transactionCode: widget.transactionCode,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text('Detail Transaksi'),
        actions: [
          IconButton(icon: Icon(Icons.print), onPressed: _printReceipt),
          _buildRefundButton(),
          // IconButton(icon: Icon(Icons.share), onPressed: _shareTransaction),
        ],
      ),
      body: Consumer<SalesReportController>(
        builder: (context, controller, child) {
          if (controller.isLoading) {
            return Center(child: CircularProgressIndicator(color: Colors.cyan));
          }

          if (controller.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red),
                  SizedBox(height: 16),
                  Text(
                    'Gagal memuat detail transaksi',
                    style: TextStyle(color: Colors.red, fontSize: 16),
                  ),
                  SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      controller.loadTransactionDetail(widget.transactionId);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan,
                    ),
                    child: Text(
                      'Coba Lagi',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }

          final transaction = controller.transactionDetail;
          if (transaction == null) {
            return Center(child: Text('Transaksi tidak ditemukan'));
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                _buildHeaderCard(transaction),
                _buildInfoSection(transaction),
                _buildItemsSection(transaction),
                _buildSummarySection(transaction),
                _buildProfitSection(transaction),
                SizedBox(height: 16),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeaderCard(TransactionDetail transaction) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.cyan,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.receipt_long, size: 48, color: Colors.white),
          ),
          SizedBox(height: 16),
          Text(
            transaction.transactionCode,
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8),
          _buildStatusBadge(transaction.status, isWhite: true),
          SizedBox(height: 16),
          Text(
            NumberFormat.currency(
              locale: 'id',
              symbol: 'Rp ',
              decimalDigits: 0,
            ).format(transaction.totalAmount),
            style: TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Total Pembayaran',
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(TransactionDetail transaction) {
    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Informasi Transaksi',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.cyan[700],
            ),
          ),
          SizedBox(height: 16),
          _buildInfoRow(Icons.person_outline, 'Kasir', transaction.cashierName),
          Divider(height: 24),
          _buildInfoRow(
            Icons.calendar_today,
            'Tanggal',
            DateFormat(
              'dd MMMM yyyy, HH:mm',
              'id',
            ).format(transaction.createdAt),
          ),
          Divider(height: 24),
          _buildInfoRow(
            _getPaymentIcon(transaction.paymentMethod),
            'Metode Pembayaran',
            _getPaymentLabel(transaction.paymentMethod),
          ),
          if (transaction.notes != null) ...[
            Divider(height: 24),
            _buildInfoRow(Icons.note_outlined, 'Catatan', transaction.notes!),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.cyan.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 20, color: Colors.cyan),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[800],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemsSection(TransactionDetail transaction) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Item Produk',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.cyan[700],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.cyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${transaction.items.length} item',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.cyan,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          ...transaction.items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Column(
              children: [
                if (index > 0) Divider(height: 24),
                _buildItemCard(item),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildItemCard(TransactionDetailItem item) {
    // Hitung total qty yang sudah di-refund untuk item ini
    final double totalRefundedQty =
        item.refundItems?.fold(0.0, (sum, r) => sum! + r.refundQuantity) ?? 0.0;
    final bool isFullyRefunded = totalRefundedQty >= item.quantity;
    final bool hasPartialRefund =
        totalRefundedQty > 0 && totalRefundedQty < item.quantity;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        item.productName.capitalize(),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color:
                              isFullyRefunded
                                  ? Colors.grey[400]
                                  : Colors.grey[800],
                          // Coret nama jika sudah di-refund total
                          decoration:
                              isFullyRefunded
                                  ? TextDecoration.lineThrough
                                  : null,
                        ),
                      ),
                      if (totalRefundedQty > 0) ...[
                        SizedBox(width: 8),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color:
                                isFullyRefunded
                                    ? Colors.red[50]
                                    : Colors.orange[50],
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color:
                                  isFullyRefunded
                                      ? Colors.red[200]!
                                      : Colors.orange[200]!,
                            ),
                          ),
                          child: Text(
                            isFullyRefunded ? 'REFUNDED' : 'PARTIAL REFUND',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color:
                                  isFullyRefunded
                                      ? Colors.red[700]
                                      : Colors.orange[800],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  if (item.variantName != null) ...[
                    SizedBox(height: 4),
                    Text(
                      item.variantName!,
                      style: TextStyle(
                        fontSize: 12,
                        color:
                            isFullyRefunded
                                ? Colors.grey[300]
                                : Colors.grey[600],
                        decoration:
                            isFullyRefunded ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ],
                  // Tampilkan info Qty yang di-refund jika ada
                  if (hasPartialRefund)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        'Direfund: $totalRefundedQty ${item.unitOfMeasure}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.red[400],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              NumberFormat.currency(
                locale: 'id',
                symbol: 'Rp ',
                decimalDigits: 0,
              ).format(item.sellingPrice * item.quantity),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isFullyRefunded ? Colors.grey[300] : Colors.cyan[700],
                decoration: isFullyRefunded ? TextDecoration.lineThrough : null,
              ),
            ),
          ],
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isFullyRefunded ? Colors.grey[50] : Colors.grey[100],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '${item.quantity} ${item.unitOfMeasure}',
                style: TextStyle(
                  fontSize: 12,
                  color: isFullyRefunded ? Colors.grey[300] : Colors.grey[700],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: 8),
            Text(
              '× ${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(item.sellingPrice)}',
              style: TextStyle(
                fontSize: 12,
                color: isFullyRefunded ? Colors.grey[300] : Colors.grey[600],
              ),
            ),
            // Spacer dan Discount tetap muncul kecuali jika isFullyRefunded Anda ingin menyembunyikannya
            if (!isFullyRefunded &&
                (item.discountAmount > 0 || item.promoDiscountAmount > 0))
              Spacer(),
            if (!isFullyRefunded && item.discountAmount > 0)
              _buildDiscountBadge(item.discountAmount),
            if (!isFullyRefunded && item.promoDiscountAmount > 0)
              _buildDiscountBadge(item.promoDiscountAmount),
          ],
        ),
      ],
    );
  }

  // Helper badge agar kode lebih bersih
  Widget _buildDiscountBadge(double amount) {
    return Container(
      margin: EdgeInsets.only(left: 4),
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        '-${NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0).format(amount)}',
        style: TextStyle(
          fontSize: 11,
          color: Colors.red,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildSummarySection(TransactionDetail transaction) {
    Map<String, double> totals = getRefundTotalsByMethod(
      transaction.refund ?? [],
    );

    // // 1. Hitung total refund yang metodenya 'cash' dan statusnya valid (approved/completed)
    // double totalRefundCash = transaction.refund!
    //     .where(
    //       (r) => (r.status == 'approved' || r.status == 'completed'),
    //       // &&
    //       // r.refundPaymentMethod.toLowerCase() == 'cash',
    //     )
    //     .fold(0.0, (sum, item) => sum + item.subtotalRefund);

    // // 2. Hitung Nilai Bersih (Total - Refund Cash)
    // double netAmountAfterRefund = transaction.totalAmount - totalRefundCash;

    return Container(
      margin: EdgeInsets.all(16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Ringkasan Pembayaran',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.cyan[700],
            ),
          ),
          SizedBox(height: 16),
          _buildSummaryRow('Subtotal', transaction.totalAmount),

          if (transaction.discount > 0) ...[
            SizedBox(height: 8),
            _buildSummaryRow('Diskon', -transaction.discount, isDiscount: true),
          ],

          SizedBox(height: 8),

          Column(
            children:
                totals.entries.map((entry) {
                  return _buildSummaryRow(
                    'Pengembalian dana ${entry.key == "qris_static" || entry.key == "qris_dynamic" ? "QRIS" : entry.key}',
                    entry.value,
                  );
                }).toList(),
          ),

          if (transaction.tax > 0) ...[
            SizedBox(height: 8),
            _buildSummaryRow('Pajak', transaction.tax),
          ],
          Divider(height: 24),
          _buildSummaryRow(
            'Total',
            transaction.totalAmount,
            isBold: true,
            isTotal: true,
          ),
          SizedBox(height: 12),
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Dibayar',
                      style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                    ),

                    Text(
                      NumberFormat.currency(
                        locale: 'id',
                        symbol: 'Rp ',
                        decimalDigits: 0,
                      ).format(transaction.amountPaid),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                  ],
                ),

                if (transaction.changeAmount > 0) ...[
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kembalian',
                        style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                      ),
                      Text(
                        NumberFormat.currency(
                          locale: 'id',
                          symbol: 'Rp ',
                          decimalDigits: 0,
                        ).format(transaction.changeAmount),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                ],

                if (transaction.openNotaPayments != null &&
                    transaction.openNotaPayments!.isNotEmpty)
                  ...transaction.openNotaPayments!
                      .map(
                        (e) => [
                          Column(
                            children: [
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Breakdown Metode Pembayaran : ',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  Text(
                                    '',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _getPaymentMethodLabel(e.paymentMethod),
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  Text(
                                    NumberFormat.currency(
                                      locale: 'id',
                                      symbol: 'Rp ',
                                      decimalDigits: 0,
                                    ).format(
                                      e.amount,
                                    ), // <--- Gunakan field amount dari 'e'
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      )
                      .expand((i) => i)
                      .toList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isBold = false,
    bool isTotal = false,
    bool isDiscount = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? Colors.cyan[700] : Colors.grey[700],
          ),
        ),
        Text(
          NumberFormat.currency(
            locale: 'id',
            symbol: 'Rp ',
            decimalDigits: 0,
          ).format(amount),
          style: TextStyle(
            fontSize: isBold ? 16 : 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color:
                isDiscount
                    ? Colors.red
                    : isTotal
                    ? Colors.cyan[700]
                    : Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildProfitSection(TransactionDetail transaction) {
    final profitPercentage = transaction.profitMargin;
    final isProfitable = transaction.grossProfit > 0;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isProfitable ? Colors.green : Colors.red,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Total Profit',
                    style: TextStyle(fontSize: 12, color: Colors.white70),
                  ),
                  SizedBox(height: 4),
                  Text(
                    NumberFormat.currency(
                      locale: 'id',
                      symbol: 'Rp ',
                      decimalDigits: 0,
                    ).format(transaction.grossProfit),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${profitPercentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          Divider(color: Colors.white30),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Modal',
                    style: TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                  Text(
                    NumberFormat.currency(
                      locale: 'id',
                      symbol: 'Rp ',
                      decimalDigits: 0,
                    ).format(transaction.totalCost),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Penjualan',
                    style: TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                  Text(
                    NumberFormat.currency(
                      locale: 'id',
                      symbol: 'Rp ',
                      decimalDigits: 0,
                    ).format(transaction.totalAmount),
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, {bool isWhite = false}) {
    Color color;
    String label;

    switch (status) {
      case 'completed':
        color = isWhite ? Colors.white : Colors.green;
        label = 'Selesai';
        break;
      case 'pending':
        color = isWhite ? Colors.white : Colors.orange;
        label = 'Pending';
        break;
      case 'cancelled':
        color = isWhite ? Colors.white : Colors.red;
        label = 'Batal';
        break;
      case 'expired':
        color = isWhite ? Colors.white : Colors.grey;
        label = 'Expired';
        break;
      default:
        color = isWhite ? Colors.white : Colors.grey;
        label = status;
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isWhite ? Colors.white.withOpacity(0.2) : color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _printReceipt() async {
    final controller = context.read<SalesReportController>();
    final transaction = controller.transactionDetail;

    if (transaction == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Data transaksi tidak tersedia'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    try {
      final bool isConnected = await PrintBluetoothThermal.connectionStatus;

      if (!isConnected) {
        _showMessage(
          'Printer not connected. Please connect printer first.',
          isError: true,
        );
        // setState(() => _isPrinting = false);
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => PengaturanPrinter()));
        return;
      }

      // Show loading
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => Center(
              child: Card(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.cyan),
                      SizedBox(height: 16),
                      Text('printing receipt...'),
                    ],
                  ),
                ),
              ),
            ),
      );

      // Get outlet data
      final services = MainServices(); // sesuaikan dengan service Anda
      final outlet = await services.getOutlet();

      if (outlet == null) {
        Navigator.pop(context); // close loading
        throw Exception('Outlet data not found');
      }

      // Get printer width from storage
      final widthStr = await storage.read(key: 'printer_width');
      final printerWidth = int.tryParse(widthStr ?? '') ?? 58;

      // Generate receipt bytes
      final bytes = await generateTransactionReceiptBytes(
        transaction,
        outlet,
        printerWidth,
        orderType: transaction.orderType ?? 'none',
      );

      Navigator.pop(context); // close loading

      // Print using your printer library
      // Contoh untuk BlueThermalPrinter:
      final result = await PrintBluetoothThermal.writeBytes(bytes);

      if (result) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Receipt printed successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        _showMessage('Failed to print receipt', isError: true);
      }
    } catch (e) {
      // Close loading if still open
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to print: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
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

  Widget _buildRefundButton() {
    return IconButton(
      icon: Icon(Icons.assignment_return),
      tooltip: 'Refund',
      onPressed: () {
        final transaction =
            context.read<SalesReportController>().transactionDetail;
        if (transaction != null) {
          _navigateToRefund(transaction);
        }
      },
    );
  }

  void _navigateToRefund(dynamic transaction) async {
    // Navigate to create refund page
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => CreateRefundPage(
              transactionId: widget.transactionId,
              transactionCode: transaction.transactionCode,
            ),
      ),
    );

    // Reload transaction detail if refund was created
    if (result == true) {
      context.read<SalesReportController>().loadTransactionDetail(
        widget.transactionId,
      );
    }
  }

  // void _shareTransaction() {
  //   // Implementasi share transaction
  //   ScaffoldMessenger.of(context).showSnackBar(
  //     SnackBar(
  //       content: Text('Fitur share akan segera tersedia'),
  //       backgroundColor: Colors.cyan,
  //     ),
  //   );
  // }

  String _getPaymentLabel(String method) {
    switch (method) {
      case 'cash':
        return 'Cash';
      case 'bank_transfer':
        return 'Transfer Bank';
      case 'e_wallet':
        return 'E-Wallet';
      case 'qris':
        return 'QRIS';
      case 'qris_static':
        return 'QRIS';
      case 'qris_dynamic':
        return 'QRIS';
      default:
        return method;
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'e_wallet':
        return Icons.account_balance_wallet;
      case 'qris':
        return Icons.qr_code;
      default:
        return Icons.payment;
    }
  }

  Map<String, double> getRefundTotalsByMethod(List<Refund> refunds) {
    Map<String, double> totals = {};

    // Kita hanya hitung yang statusnya approved atau completed
    final validRefunds = refunds.where((r) => r.isApproved || r.isCompleted);

    for (var refund in validRefunds) {
      String method =
          refund.originalPaymentMethod; // Atau originalPaymentMethod
      double amount = refund.totalRefundAmount;

      if (totals.containsKey(method)) {
        totals[method] = totals[method]! + amount;
      } else {
        totals[method] = amount;
      }
    }

    return totals;
  }

  String _getPaymentMethodLabel(String type) {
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
}
