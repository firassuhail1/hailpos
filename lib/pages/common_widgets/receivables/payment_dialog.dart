import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/AccountReceivable.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:pos/pages/common_widgets/receivables/receivable_payment_success_page.dart';
import 'package:pos/services/receivable_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/formatter.dart';

class PaymentDialog extends StatefulWidget {
  final AccountReceivable receivable;

  const PaymentDialog({Key? key, required this.receivable}) : super(key: key);

  @override
  State<PaymentDialog> createState() => _PaymentDialogState();
}

class _PaymentDialogState extends State<PaymentDialog> {
  final ReceivableService _receivableService = ReceivableService();
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _amountController;
  late TextEditingController _notesController;

  String _paymentMethod = 'cash';
  String? _selectedBank;
  String? _selectedEwallet;

  bool _isLoading = false;
  double _lateFee = 0;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  final List<String> _banks = [
    'BCA',
    'BNI',
    'BRI',
    'Mandiri',
    'CIMB Niaga',
    'Bank Lainnya',
  ];

  final List<String> _ewallets = [
    'GoPay',
    'OVO',
    'Dana',
    'ShopeePay',
    'LinkAja',
  ];

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: formatter(widget.receivable.outstandingAmount.toInt()),
    );
    _notesController = TextEditingController();
    _calculateLateFee();
  }

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _calculateLateFee() {
    if (widget.receivable.isOverdue &&
        widget.receivable.lateFeePercentage > 0) {
      final daysOverdue = widget.receivable.daysOverdue;
      if (widget.receivable.lateFeeType == 'daily') {
        _lateFee =
            widget.receivable.outstandingAmount *
            (widget.receivable.lateFeePercentage / 100) *
            daysOverdue;
      } else {
        _lateFee =
            widget.receivable.outstandingAmount *
            (widget.receivable.lateFeePercentage / 100);
      }
      setState(() {});
    }
  }

  Future<void> _processPayment() async {
    if (!_formKey.currentState!.validate()) return;

    // Validasi payment method
    if (_paymentMethod == 'bank_transfer' && _selectedBank == null) {
      _showErrorSnackBar('Pilih bank terlebih dahulu');
      return;
    }

    if (_paymentMethod == 'e_wallet' && _selectedEwallet == null) {
      _showErrorSnackBar('Pilih e-wallet terlebih dahulu');
      return;
    }

    // Confirm payment
    final confirm = await _showConfirmDialog();
    if (!confirm) return;

    setState(() => _isLoading = true);

    try {
      // Parse payment amount
      String cleanAmount = _amountController.text.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      double paymentAmount = double.tryParse(cleanAmount) ?? 0;

      // Call API
      final result = await _receivableService.createPayment(
        receivableId: widget.receivable.id,
        paymentAmount: paymentAmount,
        paymentMethod: _paymentMethod,
        bank:
            _paymentMethod == 'bank_transfer'
                ? _selectedBank?.toLowerCase()
                : null,
        ewalletType:
            _paymentMethod == 'e_wallet'
                ? _selectedEwallet?.toLowerCase()
                : null,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      setState(() => _isLoading = false);

      // Update receivable secara manual (optimistic update)
      final newReceivedAmount =
          widget.receivable.receivedAmount + result.paymentAmount;
      final newOutstandingAmount =
          widget.receivable.outstandingAmount - result.paymentAmount;
      final newStatus = newOutstandingAmount <= 0 ? 'paid' : 'partially_paid';

      // Create updated receivable object
      final updatedReceivable = AccountReceivable(
        id: widget.receivable.id,
        outletId: widget.receivable.outletId,
        transactionId: widget.receivable.transactionId,
        invoiceNumber: widget.receivable.invoiceNumber,
        customerName: widget.receivable.customerName,
        customerContact: widget.receivable.customerContact,
        invoiceDate: widget.receivable.invoiceDate,
        dueDate: widget.receivable.dueDate,
        totalAmount: widget.receivable.totalAmount,
        receivedAmount: newReceivedAmount,
        outstandingAmount: newOutstandingAmount,
        status: newStatus,
        description: widget.receivable.description,
        lateFeePercentage: widget.receivable.lateFeePercentage,
        lateFeeType: widget.receivable.lateFeeType,
        totalLateFee: widget.receivable.totalLateFee + result.lateFeeAmount,
        minimumDpAmount: widget.receivable.minimumDpAmount,
        minimumDpPercentage: widget.receivable.minimumDpPercentage,
        createdAt: widget.receivable.createdAt,
        transaction: widget.receivable.transaction,
        payments: widget.receivable.payments,
      );

      final outlet = await MainServices().getOutlet();

      // Close dialog with success result
      if (mounted) {
        Navigator.of(context).pop(true);
      }

      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (_) => ReceivablePaymentSuccessPage(
                  payment: result,
                  receivable: updatedReceivable,
                  outlet: outlet!,
                ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Gagal memproses pembayaran: $e');
    }
  }

  Future<bool> _showConfirmDialog() async {
    String cleanAmount = _amountController.text.replaceAll(
      RegExp(r'[^0-9]'),
      '',
    );
    double paymentAmount = double.tryParse(cleanAmount) ?? 0;
    double totalPayment = paymentAmount + _lateFee;

    return await showDialog<bool>(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text('Konfirmasi Pembayaran'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Jumlah Pembayaran:'),
                    Text(
                      currencyFormatter.format(paymentAmount),
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (_lateFee > 0) ...[
                      SizedBox(height: 8),
                      Text('Denda Keterlambatan:'),
                      Text(
                        currencyFormatter.format(_lateFee),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                      Divider(),
                      Text('Total Dibayar:'),
                      Text(
                        currencyFormatter.format(totalPayment),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.green,
                        ),
                      ),
                    ],
                    SizedBox(height: 8),
                    Text(
                      'Apakah Anda yakin ingin memproses pembayaran ini?',
                      style: TextStyle(fontSize: 13),
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text('Batal'),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.cyan[700],
                    ),
                    child: Text(
                      'Ya, Proses',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
        ) ??
        false;
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalPayment =
        (double.tryParse(
              _amountController.text.replaceAll(RegExp(r'[^0-9]'), ''),
            ) ??
            0) +
        _lateFee;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Container(
          padding: EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Terima Pembayaran',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed:
                          _isLoading ? null : () => Navigator.of(context).pop(),
                      icon: Icon(Icons.close),
                      padding: EdgeInsets.zero,
                      constraints: BoxConstraints(),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Text(
                  widget.receivable.customerName,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
                Divider(height: 24),

                // Outstanding Amount Info
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Sisa Hutang:', style: TextStyle(fontSize: 14)),
                      Text(
                        currencyFormatter.format(
                          widget.receivable.outstandingAmount,
                        ),
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[900],
                        ),
                      ),
                    ],
                  ),
                ),

                if (_lateFee > 0) ...[
                  SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Denda Keterlambatan:',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.red[900],
                              ),
                            ),
                            Text(
                              currencyFormatter.format(_lateFee),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.red[900],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Terlambat ${widget.receivable.daysOverdue} hari (${widget.receivable.lateFeePercentage}% ${widget.receivable.lateFeeType == 'daily' ? 'per hari' : 'sekali'})',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                SizedBox(height: 20),

                // Payment Amount
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  enabled: !_isLoading,
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                      trailingSymbol: '',
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Jumlah Bayar',
                    hintText: '0',
                    prefixIcon: Icon(Icons.money, color: Colors.cyan),
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.cyan, width: 2),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Jumlah bayar harus diisi';
                    }
                    String cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
                    final amount = double.tryParse(cleanValue);
                    if (amount == null || amount <= 0) {
                      return 'Jumlah harus lebih dari 0';
                    }
                    if (amount > widget.receivable.outstandingAmount) {
                      return 'Jumlah melebihi sisa hutang';
                    }
                    return null;
                  },
                  onChanged: (value) => setState(() {}), // Refresh total
                ),

                SizedBox(height: 16),

                // Payment Method
                Text(
                  'Metode Pembayaran',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                SizedBox(height: 12),

                _buildPaymentMethodOption('cash', 'Tunai', Icons.money),
                // _buildPaymentMethodOption(
                //   'bank_transfer',
                //   'Transfer Bank',
                //   Icons.account_balance,
                // ),
                // _buildPaymentMethodOption(
                //   'e_wallet',
                //   'E-Wallet',
                //   Icons.account_balance_wallet,
                // ),
                // _buildPaymentMethodOption('qris', 'QRIS', Icons.qr_code),

                // Bank Selection
                if (_paymentMethod == 'bank_transfer') ...[
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedBank,
                    decoration: InputDecoration(
                      labelText: 'Pilih Bank',
                      prefixIcon: Icon(
                        Icons.account_balance,
                        color: Colors.cyan,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items:
                        _banks.map((bank) {
                          return DropdownMenuItem(
                            value: bank,
                            child: Text(bank),
                          );
                        }).toList(),
                    onChanged:
                        _isLoading
                            ? null
                            : (value) => setState(() => _selectedBank = value),
                  ),
                ],

                // E-Wallet Selection
                if (_paymentMethod == 'e_wallet') ...[
                  SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _selectedEwallet,
                    decoration: InputDecoration(
                      labelText: 'Pilih E-Wallet',
                      prefixIcon: Icon(
                        Icons.account_balance_wallet,
                        color: Colors.cyan,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    items:
                        _ewallets.map((ewallet) {
                          return DropdownMenuItem(
                            value: ewallet,
                            child: Text(ewallet),
                          );
                        }).toList(),
                    onChanged:
                        _isLoading
                            ? null
                            : (value) =>
                                setState(() => _selectedEwallet = value),
                  ),
                ],

                SizedBox(height: 16),

                // Notes
                TextFormField(
                  controller: _notesController,
                  maxLines: 2,
                  enabled: !_isLoading,
                  decoration: InputDecoration(
                    labelText: 'Catatan (Opsional)',
                    hintText: 'Tambahkan catatan...',
                    prefixIcon: Icon(Icons.note_outlined, color: Colors.cyan),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.grey[300]!),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.cyan, width: 2),
                    ),
                  ),
                ),

                SizedBox(height: 20),

                // Total Payment
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.cyan.withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Dibayar:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        currencyFormatter.format(totalPayment),
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.cyan,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed:
                            _isLoading
                                ? null
                                : () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(color: Colors.grey[300]!),
                        ),
                        child: Text('Batal'),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _processPayment,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child:
                            _isLoading
                                ? SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                                : Text(
                                  'Proses Pembayaran',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentMethodOption(String method, String label, IconData icon) {
    final isSelected = _paymentMethod == method;

    return GestureDetector(
      onTap: _isLoading ? null : () => setState(() => _paymentMethod = method),
      child: Container(
        margin: EdgeInsets.only(bottom: 8),
        padding: EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.cyan.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.cyan : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? Colors.cyan : Colors.grey[600]),
            SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Colors.cyan : Colors.grey[800],
              ),
            ),
            Spacer(),
            if (isSelected) Icon(Icons.check_circle, color: Colors.cyan),
          ],
        ),
      ),
    );
  }
}
