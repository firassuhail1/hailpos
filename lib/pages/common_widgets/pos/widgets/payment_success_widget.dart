import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart'; // Untuk load asset
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/Promotion.dart';
import 'package:pos/pages/common_widgets/pos/pos.dart';
import 'package:pos/utils/capitalize.dart';
import 'package:pos/utils/platform_helper.dart';
import 'package:pos/utils/print/generate_receipt_payment_bytes.dart';
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';
import 'package:saver_gallery/saver_gallery.dart';

class PaymentSuccessPage extends StatefulWidget {
  final Map<String, dynamic> transactionData;
  final List<CartItems> cartItems;
  final Outlet outlet;
  final Map<String, dynamic>? receivableData;

  const PaymentSuccessPage({
    Key? key,
    required this.transactionData,
    required this.cartItems,
    required this.outlet,
    this.receivableData,
  }) : super(key: key);

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> {
  final GlobalKey _receiptKey = GlobalKey();
  bool _isPrinting = false;
  bool _isDownloading = false;

  bool get _isCreditTransaction => widget.receivableData != null;

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  String _toString(dynamic value, {String defaultValue = '-'}) {
    if (value == null) return defaultValue;
    if (value is String) return value.isEmpty ? defaultValue : value;
    return value.toString();
  }

  @override
  Widget build(BuildContext context) {
    final transaction = widget.transactionData['transaction'];

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          final posController = Provider.of<PosController>(
            context,
            listen: false,
          );

          posController.clearCart();
          posController.resetAfterTransaction();
          Navigator.pop(context, true);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[100],
        appBar: AppBar(
          title: Text(
            _isCreditTransaction
                ? 'Piutang Berhasil Dibuat'
                : 'Pembayaran Berhasil',
          ),
          backgroundColor: _isCreditTransaction ? Colors.cyan : Colors.green,
          foregroundColor: Colors.white,
          automaticallyImplyLeading: false,
        ),
        body: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      color: Colors.white,
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color:
                                  _isCreditTransaction
                                      ? Colors.cyan.shade50
                                      : Colors.green.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              _isCreditTransaction
                                  ? Icons.credit_card
                                  : Icons.check_circle,
                              color:
                                  _isCreditTransaction
                                      ? Colors.cyan.shade600
                                      : Color(0xFF10B981),
                              size: 64,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _isCreditTransaction
                                ? 'Piutang Berhasil Dibuat!'
                                : 'Pembayaran Berhasil!',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color:
                                  _isCreditTransaction
                                      ? Colors.cyan.shade700
                                      : Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _toString(transaction['transaction_code']),
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),

                          if (_isCreditTransaction) ...[
                            const SizedBox(height: 16),
                            _buildCreditSummaryCard(),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    RepaintBoundary(
                      key: _receiptKey,
                      child: _buildReceiptPreview(),
                    ),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),

            _buildActionButtons(),
          ],
        ),
      ),
    );
  }

  Widget _buildCreditSummaryCard() {
    if (!_isCreditTransaction) return SizedBox.shrink();

    final receivable = widget.receivableData!['receivable'];
    final totalAmount = _toDouble(receivable['total_amount']);
    // final dpAmount = _toDouble(receivable['received_amount']);
    // final outstanding = _toDouble(receivable['outstanding_amount']);

    DateTime dueDate;
    try {
      dueDate = DateTime.parse(_toString(receivable['due_date']));
    } catch (e) {
      dueDate = DateTime.now().add(Duration(days: 7));
    }

    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.cyan.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.cyan.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, color: Colors.cyan.shade700, size: 20),
              SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Customer',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                    Text(
                      _toString(receivable['customer_name']),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Colors.cyan.shade900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Divider(height: 20, color: Colors.cyan.shade200),
          _buildCreditInfoRow('Total Belanja', totalAmount),
          SizedBox(height: 8),
          _buildCreditInfoRow(
            'DP Dibayar',
            double.tryParse(
                  widget.receivableData!['receivable']['received_amount']
                      .toString(),
                ) ??
                0,
            isHighlight: true,
          ),
          SizedBox(height: 8),
          _buildCreditInfoRow(
            'Sisa Hutang',
            double.tryParse(
                  widget.receivableData!['receivable']['outstanding_amount']
                      .toString(),
                ) ??
                0,

            isDebt: true,
          ),
          Divider(height: 20, color: Colors.cyan.shade200),
          Row(
            children: [
              Icon(Icons.calendar_today, color: Colors.cyan.shade700, size: 16),
              SizedBox(width: 8),
              Text(
                'Jatuh Tempo: ${DateFormat('dd MMM yyyy').format(dueDate)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.cyan.shade900,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreditInfoRow(
    String label,
    double amount, {
    bool isHighlight = false,
    bool isDebt = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[700],
            fontWeight:
                isHighlight || isDebt ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          _formatCurrency(amount),
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color:
                isDebt
                    ? Colors.red.shade700
                    : (isHighlight ? Colors.green.shade700 : Colors.grey[800]),
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptPreview() {
    final transaction = widget.transactionData['transaction'];
    final posController = Provider.of<PosController>(context, listen: false);
    final freeItems = posController.getFreeItems();

    DateTime transactionDate;
    try {
      transactionDate = DateTime.parse(
        _toString(
          DateTime.now().toIso8601String(),
          defaultValue: DateTime.now().toIso8601String(),
        ),
      );
    } catch (e) {
      transactionDate = DateTime.now();
    }

    final itemPromoDiscount = posController.totalItemPromo;
    final cartPromoDiscount = posController.cartLevelPromoDiscount;

    double total = widget.cartItems.fold<double>(
      0,
      (sum, item) => sum + ((item.appliedTier?.price ?? 0) * item.quantity),
    );

    final double subtotal =
        (double.tryParse((transaction['subtotal'] ?? 0).toString())) ?? 0.0;
    final double safeTotal = total;
    double itemPromoDiscountTier = -(subtotal - safeTotal);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildOutletHeader(),
          const Divider(height: 32),
          _buildInfoRow(
            'Date',
            DateFormat('dd/MM/yyyy HH:mm').format(transactionDate),
          ),
          _buildInfoRow(
            'Transaction No.',
            _toString(transaction['transaction_code']),
          ),
          if (_isCreditTransaction)
            _buildInfoRow(
              'Invoice No.',
              _toString(widget.receivableData!['receivable']['invoice_number']),
            ),
          _buildInfoRow(
            'Payment Method',
            _getPaymentMethodLabel(
              _toString(
                (transaction['payment_method'] == "qris_static" ||
                        transaction['payment_method'] == 'qris_dynamic'
                    ? 'QRIS'
                    : transaction['payment_method']),
                defaultValue: 'cash',
              ),
            ),
          ),
          _buildInfoRow(
            'Customer Name',
            _toString(transaction['customer_name']),
          ),
          _buildInfoRow(
            'Table Number',
            _toString(posController.selectedTableNumber),
          ),
          const Divider(height: 32),
          const Text(
            'Item Details',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...widget.cartItems.map((item) => _buildItemRow(item)).toList(),
          const Divider(height: 32),
          if (freeItems.isNotEmpty) ...[
            const Text(
              'Get Free Items',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            ...freeItems.map((item) => _buildFreeItemRow(item)).toList(),
          ],
          const Divider(height: 32),
          _buildTotalRow(
            'Subtotal',
            _toDouble(transaction['subtotal']),
            isBold: false,
          ),
          if (widget.cartItems.any((item) => item.appliedTier != null))
            _buildTotalRow(
              'Tier Discount',
              -itemPromoDiscountTier,
              isBold: false,
              isDiscount: true,
            ),
          if (itemPromoDiscount > 0)
            _buildTotalRow(
              'Item Discount',
              -itemPromoDiscount,
              isBold: false,
              isDiscount: true,
            ),
          if ((cartPromoDiscount ?? 0) > 0)
            _buildTotalRow(
              'Promo Discount',
              -(cartPromoDiscount ?? 0),
              isBold: false,
              isDiscount: true,
            ),
          const SizedBox(height: 8),
          if (posController.totalTaxAmount > 0)
            _buildTotalRow('Pajak', _toDouble(posController.totalTaxAmount)),
          const SizedBox(height: 16),
          _buildTotalRow(
            'Total',
            _toDouble(posController.grandTotal),
            isBold: true,
          ),
          const SizedBox(height: 16),
          if (widget.transactionData['transaction']['payment_method'] ==
              'open_nota') ...[
            _buildTotalRow(
              'Down Payment',
              _toDouble(widget.transactionData['transaction']['down_payment']),
              isBold: false,
            ),
            _buildTotalRow(
              'Outstanding',
              _toDouble(
                widget.transactionData['transaction']['remaining_payment'],
              ),
              isBold: true,
              isDebt: true,
            ),
          ],
          if (_isCreditTransaction) ...[
            _buildTotalRow(
              'Down Payment',
              _toDouble(
                widget.receivableData!['receivable']['received_amount'],
              ),
              isBold: false,
            ),
            _buildTotalRow(
              'Outstanding',
              _toDouble(
                widget.receivableData!['receivable']['outstanding_amount'],
              ),
              isBold: true,
              isDebt: true,
            ),
            const SizedBox(height: 16),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.shade200),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 18,
                    color: Colors.orange.shade700,
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Due Date',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.orange.shade900,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          DateFormat('dd MMMM yyyy').format(
                            DateTime.parse(
                              _toString(
                                widget
                                    .receivableData!['receivable']['due_date'],
                              ),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.orange.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            if (widget.receivableData!['receivable']['customer_name'] !=
                null) ...[
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.person_outline,
                      size: 18,
                      color: Colors.blue.shade700,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customer',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          Text(
                            _toString(
                              widget
                                  .receivableData!['receivable']['customer_name'],
                            ),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade900,
                            ),
                          ),
                          if (widget
                                  .receivableData!['receivable']['customer_contact'] !=
                              null)
                            Text(
                              _toString(
                                widget
                                    .receivableData!['receivable']['customer_contact'],
                              ),
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue.shade700,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ] else ...[
            _buildTotalRow(
              'Cash',
              _toDouble(transaction['amount_paid']),
              isBold: false,
            ),
            if (_toDouble(transaction['change_amount']) > 0)
              _buildTotalRow(
                'Change',
                _toDouble(transaction['change_amount']),
                isBold: false,
              ),
          ],
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Thank You',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ),
          if (_isCreditTransaction) ...[
            SizedBox(height: 8),
            Center(
              child: Text(
                '** UNPAID **',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOutletHeader() {
    return Column(
      children: [
        if (widget.outlet.image != null && widget.outlet.image!.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                widget.outlet.image!,
                height: 60,
                width: 60,
                fit: BoxFit.contain,
                errorBuilder:
                    (context, error, stackTrace) => const SizedBox.shrink(),
              ),
            ),
          ),
        Text(
          widget.outlet.outletName,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        if (widget.outlet.streetAddress != null &&
            widget.outlet.streetAddress!.isNotEmpty)
          Text(
            widget.outlet.streetAddress!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
        if (widget.outlet.noHp != null && widget.outlet.noHp!.isNotEmpty)
          Text(
            widget.outlet.noHp!,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[600])),
          Flexible(
            child: Text(
              value,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemRow(CartItems item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.getDisplayName().capitalize(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.quantity.toStringAsFixed(item.quantity.truncateToDouble() == item.quantity ? 0 : 2)} x ${_formatCurrency(item.getEffectivePrice())}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatCurrency(
                  item.appliedTier != null
                      ? item.appliedTier!.price * item.quantity
                      : item.totalHarga ?? 0,
                ),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          if (item.appliedTier != null || (item.promoDiscountAmount ?? 0) > 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      item.appliedTier != null
                          ? 'Tier Discount'
                          : 'Promo Discount',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.green.shade700,
                        fontWeight: FontWeight.w500,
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

  Widget _buildFreeItemRow(FreeItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.displayName.capitalize(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${item.quantity.toStringAsFixed(item.quantity.truncateToDouble() == item.quantity ? 0 : 2)}x',
                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTotalRow(
    String label,
    dynamic value, {
    bool isBold = false,
    bool isDiscount = false,
    bool isDebt = false,
  }) {
    double amount = _toDouble(value);

    Color textColor = Colors.black;
    if (isDiscount) textColor = Colors.green.shade700;
    if (isDebt) textColor = Colors.red.shade700;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: textColor,
            ),
          ),
          Text(
            _formatCurrency(amount.abs()),
            style: TextStyle(
              fontSize: isBold ? 16 : 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            if (PlatformHelper.isMobileNative) ...[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isPrinting ? null : _printReceipt,
                  icon:
                      _isPrinting
                          ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                          : const Icon(Icons.print),
                  label: Text(_isPrinting ? 'Printing...' : 'Print'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: BorderSide(color: Colors.blue.shade600),
                    foregroundColor: Colors.blue.shade600,
                  ),
                ),
              ),
            ],
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: _isDownloading ? null : _downloadReceipt,
                icon:
                    _isDownloading
                        ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                        : const Icon(Icons.download),
                label: Text(_isDownloading ? 'Downloading...' : 'Download'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  side: BorderSide(color: Color(0xFF10B981)),
                  foregroundColor: Color(0xFF10B981),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _finishTransaction,
                icon: const Icon(Icons.check),
                label: const Text('Done'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: Colors.blue.shade600,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _printReceipt() async {
    setState(() => _isPrinting = true);

    try {
      final bool isConnected = await PrintBluetoothThermal.connectionStatus;

      if (!isConnected) {
        _showMessage(
          'Printer not connected. Please connect printer first.',
          isError: true,
        );
        setState(() => _isPrinting = false);
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => PengaturanPrinter()));
        return;
      }

      List<int> bytes = await generateReceiptBytes(
        context,
        widget.transactionData,
        widget.cartItems,
        widget.outlet,
        widget.receivableData,
        _isCreditTransaction,
      );
      final result = await PrintBluetoothThermal.writeBytes(bytes);

      if (result) {
        _showMessage(
          _isCreditTransaction
              ? 'Down payment receipt printed successfully'
              : 'Receipt printed successfully',
        );
      } else {
        _showMessage('Failed to print receipt', isError: true);
      }
    } catch (e) {
      _showMessage('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isPrinting = false);
    }
  }

  Future<void> _downloadReceipt() async {
    setState(() => _isDownloading = true);

    try {
      if (_receiptKey.currentContext == null) {
        _showMessage('Failed to get receipt context', isError: true);
        setState(() => _isDownloading = false);
        return;
      }

      final boundary =
          _receiptKey.currentContext!.findRenderObject()
              as RenderRepaintBoundary?;

      if (boundary == null) {
        _showMessage('Failed to get render object', isError: true);
        setState(() => _isDownloading = false);
        return;
      }

      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      if (byteData == null) {
        _showMessage('Failed to convert image to bytes', isError: true);
        setState(() => _isDownloading = false);
        return;
      }

      Uint8List pngBytes = byteData.buffer.asUint8List();
      String fileName =
          _isCreditTransaction
              ? "receipt_dp_${_toString(widget.receivableData!['receivable']['invoice_number'], defaultValue: 'unknown')}.png"
              : "receipt_${_toString(widget.transactionData['transaction']['transaction_code'], defaultValue: 'unknown')}.png";

      if (PlatformHelper.isWeb) {
        // await _downloadForWeb(pngBytes, fileName);
      } else {
        await _downloadForMobile(pngBytes, fileName);
      }

      _showMessage(
        _isCreditTransaction
            ? 'Down payment receipt saved successfully'
            : 'Receipt saved successfully',
      );
    } catch (e) {
      _showMessage('Error: ${e.toString()}', isError: true);
    } finally {
      setState(() => _isDownloading = false);
    }
  }

  /// Download untuk Web
  // Future<void> _downloadForWeb(Uint8List bytes, String fileName) async {
  //   // Import dart:html secara dinamis menggunakan conditional import
  //   final blob = html.Blob([bytes]);
  //   final url = html.Url.createObjectUrlFromBlob(blob);

  //   html.AnchorElement(href: url)
  //     ..setAttribute('download', fileName)
  //     ..click();
  //   html.Url.revokeObjectUrl(url);
  // }

  Future<void> _downloadForMobile(Uint8List bytes, String fileName) async {
    if (await Permission.storage.request().isGranted ||
        await Permission.photos.request().isGranted ||
        await Permission.mediaLibrary.request().isGranted) {
      await SaverGallery.saveImage(
        bytes,
        fileName: fileName,
        skipIfExists: false,
        androidRelativePath: "Pictures/Hailpos",
      );
    } else {
      throw Exception('Storage permission denied');
    }
  }

  void _finishTransaction() {
    final posController = Provider.of<PosController>(context, listen: false);

    posController.clearCart();
    posController.resetAfterTransaction();

    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => Pos()));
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

  String _formatCurrency(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  String _getPaymentMethodLabel(String method) {
    switch (method.toLowerCase()) {
      case 'cash':
        return 'Cash';
      case 'bank_transfer':
        return 'Bank Transfer';
      case 'e_wallet':
        return 'E-Wallet';
      case 'qris':
        return 'QRIS';
      case 'credit':
        return 'Credit';
      case 'open_nota':
        return 'Open Nota/Bill';
      default:
        return method;
    }
  }
}
