import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/AccountReceivable.dart';
import 'package:pos/models/AccountReceivablePayment.dart';
import 'package:pos/models/PaymentMethod.dart';
import 'package:pos/pages/common_widgets/receivables/receivable_payment_success_page.dart';
import 'package:pos/services/payment_method_services.dart';
import 'package:pos/services/receivable_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/capitalize.dart';

class ReceivableDetailPage extends StatefulWidget {
  final int receivableId;

  const ReceivableDetailPage({Key? key, required this.receivableId})
    : super(key: key);

  @override
  State<ReceivableDetailPage> createState() => _ReceivableDetailPageState();
}

class _ReceivableDetailPageState extends State<ReceivableDetailPage> {
  final ReceivableService _receivableService = ReceivableService();
  final PaymentMethodService _paymentMethodService = PaymentMethodService();

  AccountReceivable? _receivable;
  bool _isLoading = true;

  // Color scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  static const Color backgroundCyan = Color(0xFFE0F7FA);

  final currencyFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final receivable = await _receivableService.getReceivableDetail(
        widget.receivableId,
      );
      setState(() {
        _receivable = receivable;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Gagal memuat detail, periksa koneksi anda.');
    }
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _showPaymentDialog() async {
    if (_receivable == null) return;

    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => ReceivablePaymentDialog(
            receivable: _receivable!,
            paymentMethodService: _paymentMethodService,
            receivableService: _receivableService,
          ),
    );

    if (result == true) {
      _showSuccessSnackBar('Pembayaran berhasil dicatat!');
      _loadDetail();

      if (_receivable!.status == 'paid') {
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Detail Piutang',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryCyan,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body:
          _isLoading
              ? _buildLoadingState()
              : _receivable == null
              ? _buildErrorState()
              : RefreshIndicator(
                onRefresh: _loadDetail,
                color: primaryCyan,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 16),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            _buildCustomerInfo(),
                            const SizedBox(height: 16),
                            _buildPaymentSummary(),
                            const SizedBox(height: 16),
                            _buildPaymentHistory(),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      floatingActionButton:
          _receivable != null && _receivable!.status != 'paid'
              ? FloatingActionButton.extended(
                onPressed: _showPaymentDialog,
                backgroundColor: primaryCyan,
                icon: const Icon(Icons.payment_rounded, color: Colors.white),
                label: const Text(
                  'Terima Pembayaran',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
              : null,
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(color: primaryCyan, strokeWidth: 3),
          const SizedBox(height: 16),
          Text(
            'Memuat detail piutang...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: const BoxDecoration(
              color: backgroundCyan,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 80,
              color: primaryCyan,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Data Tidak Ditemukan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: darkCyan,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Piutang tidak tersedia',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final statusColor = _receivable!.getStatusColor();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primaryCyan, darkCyan],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  _receivable!.invoiceNumber,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _receivable!.getStatusText(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Sisa Hutang',
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            currencyFormatter.format(_receivable!.outstandingAmount),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (_receivable!.isOverdue) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.red.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red[300]!),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.warning_rounded,
                    color: Colors.white,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Terlambat ${_receivable!.daysOverdue} hari',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCustomerInfo() {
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: primaryCyan.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: primaryCyan,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Informasi Customer',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[200]),
          const SizedBox(height: 16),
          _buildInfoRow(
            Icons.person_rounded,
            'Nama Customer',
            _receivable!.customerName.capitalize(),
          ),
          if (_receivable!.customerContact != null) ...[
            const SizedBox(height: 12),
            _buildInfoRow(
              Icons.phone_rounded,
              'Kontak',
              _receivable!.customerContact!,
            ),
          ],
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.calendar_today_rounded,
            'Tanggal Invoice',
            DateFormat('dd MMMM yyyy').format(_receivable!.invoiceDate),
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            Icons.event_rounded,
            'Jatuh Tempo',
            DateFormat('dd MMMM yyyy').format(_receivable!.dueDate),
            valueColor: _receivable!.isOverdue ? Colors.red : null,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: primaryCyan),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentSummary() {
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
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: Color(0xFF10B981),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Ringkasan Pembayaran',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[200]),
          const SizedBox(height: 16),
          _buildSummaryRow('Total Tagihan', _receivable!.totalAmount),
          const SizedBox(height: 12),
          _buildSummaryRow(
            'Sudah Dibayar',
            _receivable!.receivedAmount,
            color: const Color(0xFF10B981),
          ),
          if (_receivable!.totalLateFee > 0) ...[
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Total Denda',
              _receivable!.totalLateFee,
              color: Colors.red,
            ),
          ],
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[200]),
          const SizedBox(height: 16),
          _buildSummaryRow(
            'Sisa Hutang',
            _receivable!.outstandingAmount,
            isBold: true,
            isLarge: true,
            color:
                _receivable!.outstandingAmount > 0
                    ? Colors.red
                    : const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    double amount, {
    bool isBold = false,
    bool isLarge = false,
    Color? color,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isLarge ? 15 : 14,
            color: isBold ? Colors.black87 : Colors.grey[700],
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
        Text(
          currencyFormatter.format(amount),
          style: TextStyle(
            fontSize: isLarge ? 16 : 14,
            color: color ?? Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildPaymentHistory() {
    final payments = _receivable!.payments ?? [];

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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      Icons.history_rounded,
                      color: Color(0xFF3B82F6),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Riwayat Pembayaran',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: primaryCyan.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${payments.length}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: primaryCyan,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Divider(height: 1, color: Colors.grey[200]),
          const SizedBox(height: 16),
          if (payments.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Column(
                  children: [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Belum ada pembayaran',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: payments.length,
              separatorBuilder:
                  (context, index) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: Colors.grey[200]),
                  ),
              itemBuilder: (context, index) {
                final payment = payments[index];
                return _buildPaymentItem(payment);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentItem(AccountReceivablePayment payment) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundCyan.withOpacity(0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryCyan.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 14,
                          color: Colors.grey[600],
                        ),
                        const SizedBox(width: 6),
                        Text(
                          DateFormat(
                            'dd MMM yyyy, HH:mm',
                          ).format(payment.paymentDate),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          Icons.payment_rounded,
                          size: 14,
                          color: primaryCyan,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          payment.getPaymentMethodName(),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    currencyFormatter.format(payment.paymentAmount),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF10B981),
                    ),
                  ),
                  if (payment.lateFeeAmount > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Denda: ${currencyFormatter.format(payment.lateFeeAmount)}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
          if (payment.notes != null && payment.notes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.note_outlined, size: 14, color: Colors.grey[600]),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      payment.notes!,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.receipt_outlined, size: 13, color: Colors.grey[600]),
              const SizedBox(width: 6),
              Text(
                'No. Struk: ${payment.receiptNumber}',
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ===================================================
// RECEIVABLE PAYMENT DIALOG - WITH PAYMENT METHOD
// ===================================================

class ReceivablePaymentDialog extends StatefulWidget {
  final AccountReceivable receivable;
  final PaymentMethodService paymentMethodService;
  final ReceivableService receivableService;

  const ReceivablePaymentDialog({
    Key? key,
    required this.receivable,
    required this.paymentMethodService,
    required this.receivableService,
  }) : super(key: key);

  @override
  State<ReceivablePaymentDialog> createState() =>
      _ReceivablePaymentDialogState();
}

class _ReceivablePaymentDialogState extends State<ReceivablePaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  List<PaymentMethod> _availablePaymentMethods = [];
  PaymentMethod? _selectedPaymentMethod;
  bool _loadingMethods = true;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    try {
      final methods =
          await widget.paymentMethodService.getActivePaymentMethods();
      setState(() {
        _availablePaymentMethods =
            methods
                .where((m) => m.type != 'open_nota' && m.type != 'credit')
                .toList();
        _selectedPaymentMethod = methods.isNotEmpty ? methods.first : null;
        _loadingMethods = false;
      });
    } catch (e) {
      setState(() => _loadingMethods = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Gagal memuat metode pembayaran, periksan koneksi anda.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;

    final cleanValue = _amountController.text.replaceAll('.', '');
    final amount = double.parse(cleanValue);

    setState(() => _isSubmitting = true);

    try {
      // Handle QRIS Static
      if (_selectedPaymentMethod?.type == 'qris_static') {
        final confirmed = await _showQrisStaticDialog(amount);
        if (confirmed != true) {
          setState(() => _isSubmitting = false);
          return;
        }
      }

      // Handle Bank Transfer
      if (_selectedPaymentMethod?.type == 'bank_transfer') {
        final confirmed = await _showBankTransferDialog(amount);
        if (confirmed != true) {
          setState(() => _isSubmitting = false);
          return;
        }
      }

      // Create payment
      final payment = await widget.receivableService.createPayment(
        receivableId: widget.receivable.id,
        paymentAmount: amount,
        paymentMethod: _selectedPaymentMethod!.type,
        bank:
            _selectedPaymentMethod?.type == 'bank_transfer'
                ? _selectedPaymentMethod?.bankName?.toLowerCase()
                : null,
        ewalletType:
            _selectedPaymentMethod?.type == 'e_wallet'
                ? _selectedPaymentMethod?.name.toLowerCase()
                : null,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      // Update receivable secara manual (optimistic update)
      final newReceivedAmount =
          widget.receivable.receivedAmount + payment.paymentAmount;
      final newOutstandingAmount =
          widget.receivable.outstandingAmount - payment.paymentAmount;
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
        totalLateFee: widget.receivable.totalLateFee + payment.lateFeeAmount,
        minimumDpAmount: widget.receivable.minimumDpAmount,
        minimumDpPercentage: widget.receivable.minimumDpPercentage,
        createdAt: widget.receivable.createdAt,
        transaction: widget.receivable.transaction,
        payments: widget.receivable.payments,
      );

      // Get outlet
      final outlet = await MainServices().getOutlet();

      setState(() => _isSubmitting = false);

      // Close dialog
      if (mounted) {
        Navigator.of(context).pop(true);
      }

      // Navigate to success page
      if (mounted && outlet != null) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder:
                (_) => ReceivablePaymentSuccessPage(
                  payment: payment,
                  receivable: updatedReceivable,
                  outlet: outlet,
                ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isSubmitting = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memproses pembayaran: $e')),
        );
      }
    }
  }

  Future<bool?> _showQrisStaticDialog(double amount) async {
    final qrImage = _selectedPaymentMethod?.qrImage;

    if (qrImage == null || qrImage.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('QR Code tidak tersedia')));
      }
      return false;
    }

    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('QRIS Static'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tunjukkan QR Code ini ke customer:'),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Image.network(
                    qrImage,
                    width: 250,
                    height: 250,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      return const Icon(
                        Icons.error,
                        size: 100,
                        color: Colors.red,
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Jumlah: ${currencyFormat.format(amount)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Apakah customer sudah melakukan pembayaran?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text(
                  'Ya, Sudah Bayar',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  Future<bool?> _showBankTransferDialog(double amount) async {
    final method = _selectedPaymentMethod!;
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text('Transfer Bank - ${method.bankName}'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Informasi Rekening:'),
                const SizedBox(height: 16),
                _buildBankInfoRow('Bank', method.bankName ?? '-'),
                _buildBankInfoRow(
                  'Nomor Rekening',
                  method.accountNumber ?? '-',
                ),
                _buildBankInfoRow('Atas Nama', method.accountName ?? '-'),
                const Divider(height: 24),
                _buildBankInfoRow(
                  'Total Transfer',
                  currencyFormat.format(amount),
                  isTotal: true,
                ),
                const SizedBox(height: 16),
                const Text(
                  'Apakah customer sudah melakukan transfer?',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                child: const Text(
                  'Ya, Sudah Transfer',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
  }

  Widget _buildBankInfoRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey[700],
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isTotal ? Colors.green : Colors.black87,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.payment_rounded,
              color: Color(0xFF10B981),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Terima Pembayaran', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
      content:
          _loadingMethods
              ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
              : Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Outstanding amount info
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.orange.shade200),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Sisa Hutang:',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(
                              currencyFormat.format(
                                widget.receivable.outstandingAmount,
                              ),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Color(0xFF00BCD4),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Amount Field
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Jumlah Pembayaran',
                          prefixText: 'Rp ',
                          helperText:
                              'Maks: ${currencyFormat.format(widget.receivable.outstandingAmount)}',
                          border: const OutlineInputBorder(),
                        ),
                        inputFormatters: [
                          CurrencyInputFormatter(
                            thousandSeparator: ThousandSeparator.Period,
                            mantissaLength: 0,
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Jumlah harus diisi';
                          }
                          final cleanValue = value.replaceAll('.', '');
                          final amount = double.tryParse(cleanValue);
                          if (amount == null || amount <= 0) {
                            return 'Jumlah tidak valid';
                          }
                          if (amount > widget.receivable.outstandingAmount) {
                            return 'Melebihi sisa hutang';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Payment Method Selection
                      if (_availablePaymentMethods.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange[50],
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.orange.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.warning_amber,
                                color: Colors.orange[700],
                              ),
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
                        DropdownButtonFormField<PaymentMethod>(
                          value: _selectedPaymentMethod,
                          decoration: const InputDecoration(
                            labelText: 'Metode Pembayaran',
                            border: OutlineInputBorder(),
                          ),
                          isExpanded: true,
                          items:
                              _availablePaymentMethods.map((method) {
                                return DropdownMenuItem(
                                  value: method,
                                  child: Row(
                                    children: [
                                      Icon(
                                        _getIconForType(method.type),
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Text(method.name),
                                    ],
                                  ),
                                );
                              }).toList(),
                          onChanged: (value) {
                            setState(() => _selectedPaymentMethod = value);
                          },
                        ),

                      // Payment Method Info
                      if (_selectedPaymentMethod != null) ...[
                        const SizedBox(height: 16),
                        _buildPaymentMethodInfo(_selectedPaymentMethod!),
                      ],

                      const SizedBox(height: 16),

                      // Notes Field
                      TextFormField(
                        controller: _notesController,
                        decoration: const InputDecoration(
                          labelText: 'Catatan (Opsional)',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
        ),
        ElevatedButton(
          onPressed:
              _availablePaymentMethods.isEmpty || _isSubmitting
                  ? null
                  : _submitPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
          ),
          child:
              _isSubmitting
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                  : const Text('Proses'),
        ),
      ],
    );
  }

  Widget _buildPaymentMethodInfo(PaymentMethod method) {
    final color = _getColorForType(method.type);

    String infoText = '';
    IconData infoIcon = Icons.info_outline;

    switch (method.type) {
      case 'cash':
        infoText = 'Pembayaran tunai langsung';
        infoIcon = Icons.money;
        break;
      case 'bank_transfer':
        infoText =
            'Transfer ke ${method.bankName}\n${method.accountNumber}\na/n ${method.accountName}';
        infoIcon = Icons.account_balance;
        break;
      case 'qris_static':
        infoText = 'QR Code akan ditampilkan (konfirmasi manual)';
        infoIcon = Icons.qr_code_2;
        break;
      case 'qris_dynamic':
        infoText = 'QR Code via Midtrans (verifikasi otomatis)';
        infoIcon = Icons.qr_code_scanner;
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
          Icon(infoIcon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              infoText,
              style: TextStyle(fontSize: 12, color: color.withOpacity(0.8)),
            ),
          ),
        ],
      ),
    );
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

  @override
  void dispose() {
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}
