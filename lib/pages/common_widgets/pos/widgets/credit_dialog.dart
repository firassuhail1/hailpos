// credit_dialog.dart (UPDATED with Dynamic Payment Methods)

import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/PaymentMethod.dart';
import 'package:pos/services/payment_method_services.dart';

class CreditDialog extends StatefulWidget {
  final double totalAmount;
  final Outlet outlet;

  const CreditDialog({
    Key? key,
    required this.totalAmount,
    required this.outlet,
  }) : super(key: key);

  @override
  State<CreditDialog> createState() => _CreditDialogState();
}

class _CreditDialogState extends State<CreditDialog> {
  final PaymentMethodService _paymentMethodService = PaymentMethodService();
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _contactController = TextEditingController();
  final _dpController = TextEditingController();

  List<PaymentMethod> _availablePaymentMethods = [];
  PaymentMethod? _selectedPaymentMethod;
  bool _loadingMethods = true;

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  double? _minimumDp;

  @override
  void initState() {
    super.initState();
    _calculateMinimumDp();
    _loadPaymentMethods();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _contactController.dispose();
    _dpController.dispose();
    super.dispose();
  }

  void _calculateMinimumDp() {
    if (!widget.outlet.requireMinimumDp!) {
      _minimumDp = 0;
      return;
    }

    if (widget.outlet.minimumDpType == 'percentage') {
      _minimumDp =
          widget.totalAmount * (widget.outlet.minimumDpPercentage! / 100);
    } else {
      _minimumDp = widget.outlet.minimumDpAmount;
    }
  }

  Future<void> _loadPaymentMethods() async {
    setState(() => _loadingMethods = true);
    try {
      final methods = await _paymentMethodService.getActivePaymentMethods();
      setState(() {
        _availablePaymentMethods =
            methods
                .where((m) => m.type != 'open_nota' && m.type != 'credit')
                .toList();
        _selectedPaymentMethod = methods.firstWhere(
          (m) => m.type == 'cash',
          orElse:
              // ignore: cast_from_null_always_fails
              () => methods.isNotEmpty ? methods.first : null as PaymentMethod,
        );
        _loadingMethods = false;
      });
    } catch (e) {
      setState(() => _loadingMethods = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat metode pembayaran, periksa koneksi anda'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    // Validasi payment method selected
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih metode pembayaran terlebih dahulu'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Parse DP amount
    String cleanDp = _dpController.text.replaceAll(RegExp(r'[^0-9]'), '');
    double dpAmount = double.tryParse(cleanDp) ?? 0;

    // Return data
    Navigator.of(context).pop({
      'customer_name': _nameController.text.trim(),
      'customer_contact': _contactController.text.trim(),
      'dp_amount': dpAmount,
      'payment_method_payment': _selectedPaymentMethod!.type,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Container(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Kredit Customer',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Total: ${currencyFormatter.format(widget.totalAmount)}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.cyan[700],
                  ),
                ),
                const Divider(height: 24),

                // Customer Name
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Nama Customer *',
                    hintText: 'Masukkan nama customer',
                    prefixIcon: const Icon(Icons.person_outline),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Nama customer harus diisi';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Customer Contact
                TextFormField(
                  controller: _contactController,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: 'Nomor HP (Opsional)',
                    hintText: 'Contoh: 08123456789',
                    prefixIcon: const Icon(Icons.phone_outlined),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // DP Amount
                TextFormField(
                  controller: _dpController,
                  onChanged: (value) {
                    setState(() {});
                  },
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    CurrencyInputFormatter(
                      thousandSeparator: ThousandSeparator.Period,
                      mantissaLength: 0,
                      trailingSymbol: '',
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: 'DP / Uang Muka *',
                    hintText: 'Masukkan jumlah DP',
                    prefixIcon: const Icon(Icons.payments_outlined),
                    prefixText: 'Rp ',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    helperText:
                        _minimumDp! > 0
                            ? 'Minimum DP: ${currencyFormatter.format(_minimumDp!)}'
                            : 'DP boleh Rp 0 (full hutang)',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'DP harus diisi (0 jika full hutang)';
                    }
                    String cleanValue = value.replaceAll(RegExp(r'[^0-9]'), '');
                    double dpAmount = double.tryParse(cleanValue) ?? 0;

                    if (dpAmount > widget.totalAmount) {
                      return 'DP tidak boleh lebih dari total';
                    }

                    if (_minimumDp! > 0 && dpAmount < _minimumDp!) {
                      return 'DP minimal ${currencyFormatter.format(_minimumDp!)}';
                    }

                    return null;
                  },
                ),
                const SizedBox(height: 20),

                if (_dpController.text != "0") ...[
                  // Payment Method Section
                  Text(
                    'Metode Pembayaran DP',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Loading or Payment Methods
                  if (_loadingMethods)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: const [
                            CircularProgressIndicator(),
                            SizedBox(height: 12),
                            Text('Memuat metode pembayaran...'),
                          ],
                        ),
                      ),
                    )
                  else if (_availablePaymentMethods.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.orange.shade200),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.warning_amber, color: Colors.orange[700]),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Tidak ada metode pembayaran aktif',
                              style: TextStyle(color: Colors.orange[900]),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Column(
                      children:
                          _availablePaymentMethods.map((method) {
                            return _buildPaymentMethodOption(method);
                          }).toList(),
                    ),
                  // Payment Method Details (if selected)
                  if (_selectedPaymentMethod != null) ...[
                    const SizedBox(height: 16),
                    _buildPaymentMethodDetails(_selectedPaymentMethod!),
                  ],
                ],

                const SizedBox(height: 24),

                // Info Box
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Colors.blue[700],
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Jatuh tempo: ${widget.outlet.defaultCreditDays} hari dari sekarang',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[900],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        onPressed:
                            _availablePaymentMethods.isEmpty ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan[700],
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Proses',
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

  Widget _buildPaymentMethodOption(PaymentMethod method) {
    final isSelected = _selectedPaymentMethod?.id == method.id;
    final color = _getColorForType(method.type);
    final icon = _getIconForType(method.type);

    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = method),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: isSelected ? color : Colors.grey[600]),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                method.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? color : Colors.grey[800],
                ),
              ),
            ),
            if (isSelected) Icon(Icons.check_circle, color: color),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentMethodDetails(PaymentMethod method) {
    final color = _getColorForType(method.type);
    String detailText = '';
    IconData detailIcon = Icons.info_outline;

    switch (method.type) {
      case 'cash':
        detailText = 'Pembayaran DP dengan tunai langsung';
        detailIcon = Icons.money;
        break;
      case 'bank_transfer':
        detailText =
            'Transfer ke ${method.bankName}\n${method.accountNumber}\na/n ${method.accountName}';
        detailIcon = Icons.account_balance;
        break;
      case 'qris_static':
        detailText = 'Scan QR Code untuk pembayaran DP (konfirmasi manual)';
        detailIcon = Icons.qr_code_2;
        break;
      case 'qris_dynamic':
        detailText = 'QR Code akan digenerate otomatis via Midtrans';
        detailIcon = Icons.qr_code_scanner;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(detailIcon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              detailText,
              style: TextStyle(fontSize: 12, color: Colors.grey[800]),
            ),
          ),
        ],
      ),
    );
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'cash':
        return Colors.green;
      case 'bank_transfer':
        return Colors.blue;
      case 'qris_static':
      case 'qris_dynamic':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'cash':
        return Icons.payments;
      case 'bank_transfer':
        return Icons.account_balance;
      case 'qris_static':
        return Icons.qr_code_2;
      case 'qris_dynamic':
        return Icons.qr_code_scanner;
      default:
        return Icons.payment;
    }
  }
}
