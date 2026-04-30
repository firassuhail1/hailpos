import 'package:flutter/material.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:intl/intl.dart';
import 'package:pos/models/OpenNota.dart';
import 'package:pos/models/PaymentMethod.dart';
import 'package:pos/pages/common_widgets/open_nota/edit_open_nota.dart';
import 'package:pos/pages/common_widgets/pos/widgets/opennota_payment_success_widget.dart';
// import 'package:pos/pages/common_widgets/pos/widgets/bank_payment_widget.dart';
// import 'package:pos/pages/common_widgets/pos/widgets/ewallet_payment_widget.dart';
// import 'package:pos/pages/common_widgets/pos/widgets/qris_payment_widget.dart';
import 'package:pos/services/open_nota_services.dart';
import 'package:pos/services/payment_method_services.dart';
import 'package:pos/services/services.dart';

class OpenNotaDetailPage extends StatefulWidget {
  final int notaId;
  final OpenNotaService openNotaService;

  const OpenNotaDetailPage({
    Key? key,
    required this.notaId,
    required this.openNotaService,
  }) : super(key: key);

  @override
  State<OpenNotaDetailPage> createState() => _OpenNotaDetailPageState();
}

class _OpenNotaDetailPageState extends State<OpenNotaDetailPage> {
  final PaymentMethodService _paymentMethodService = PaymentMethodService();
  OpenNota? _nota;
  bool _isLoading = false;

  // Color scheme - konsisten dengan halaman lain
  static const Color primaryCyan = Color(0xFF00BCD4);

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() => _isLoading = true);
    try {
      final nota = await widget.openNotaService.getOpenNotaDetail(
        widget.notaId,
      );
      setState(() => _nota = nota);
    } catch (e) {
      _showError('Gagal memuat detail: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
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

  void _showSuccess(String message) {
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

  Future<void> _editItems() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => EditOpenNotaItemsPage(
              nota: _nota!,
              openNotaService: widget.openNotaService,
            ),
      ),
    );

    if (result == true) {
      _loadDetail();
    }
  }

  Future<void> _addPayment() async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder:
          (context) => AddPaymentDialog(
            remainingAmount: _nota!.remainingPayment,
            paymentMethodService: _paymentMethodService,
          ),
    );

    if (result != null) {
      try {
        setState(() => _isLoading = true);

        final response = await widget.openNotaService.addPayment(
          notaId: widget.notaId,
          amount: result['amount'],
          paymentMethodId: result['payment_method_id'],
        );

        setState(() => _isLoading = false);

        if (response['success']) {
          _showSuccess('Pembayaran berhasil ditambahkan');
          await _loadDetail();

          if (!mounted) return;

          final outlet = await MainServices().getOutlet();
          if (!mounted || outlet == null) return;

          final latestPayment = _nota!.payments.last;

          await Navigator.of(context).push(
            MaterialPageRoute(
              builder:
                  (_) => OpenNotaPaymentSuccessPage(
                    nota: _nota!,
                    outlet: outlet,
                    latestPayment: latestPayment,
                    paymentType: OpenNotaPaymentType.addPayment,
                  ),
            ),
          );
        } else {
          _showError(response['message'] ?? 'Gagal menambahkan pembayaran');
        }
      } catch (e) {
        setState(() => _isLoading = false);
        _showError('Gagal menambahkan pembayaran: $e');
      }
    }
  }

  Future<void> _closeNota() async {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle_rounded,
                    color: Color(0xFF10B981),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Tutup Open Nota',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Pelunasan:'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.amber[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.amber[200]!),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Sisa Bayar:',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                      Text(
                        currencyFormat.format(_nota!.remainingPayment),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: primaryCyan,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Text('Lanjutkan menutup nota?'),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF10B981),
                  foregroundColor: Colors.white,
                ),
                child: const Text('Tutup Nota'),
              ),
            ],
          ),
    );

    if (confirm == true) {
      final result = await showDialog<Map<String, dynamic>>(
        context: context,
        builder:
            (context) => CloseNotaPaymentDialog(
              remainingAmount: _nota!.remainingPayment,
              paymentMethodService: _paymentMethodService,
            ),
      );

      if (result != null) {
        try {
          setState(() => _isLoading = true);

          await widget.openNotaService.closeOpenNota(
            notaId: widget.notaId,
            paymentMethodId: result['payment_method_id'],
          );

          // Reload nota untuk dapat data + payment terbaru dari server
          await _loadDetail();

          if (!mounted) return;

          final outlet = await MainServices().getOutlet();
          if (!mounted || outlet == null) {
            Navigator.pop(context, true);
            return;
          }

          final latestPayment = _nota!.payments.last;

          setState(() => _isLoading = false);

          // pushReplacement: detail page tidak perlu ada di stack setelah nota ditutup
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder:
                  (_) => OpenNotaPaymentSuccessPage(
                    nota: _nota!,
                    outlet: outlet,
                    latestPayment: latestPayment,
                    paymentType: OpenNotaPaymentType.closeNota,
                  ),
            ),
          );
        } catch (e) {
          setState(() => _isLoading = false);
          _showError('Gagal menutup nota: $e');
        }
      }
    }
  }

  Future<void> _cancelNota() async {
    final reasonController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.cancel_rounded,
                    color: Colors.red,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Batalkan Open Nota',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Alasan pembatalan:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonController,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan alasan...',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Kembali',
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (reasonController.text.trim().isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Row(
                          children: const [
                            Icon(Icons.warning, color: Colors.white),
                            SizedBox(width: 12),
                            Expanded(child: Text('Alasan harus diisi')),
                          ],
                        ),
                        backgroundColor: Colors.orange,
                      ),
                    );
                    return;
                  }
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Batalkan Nota'),
              ),
            ],
          ),
    );

    if (confirm == true) {
      try {
        setState(() => _isLoading = true);
        await widget.openNotaService.cancelOpenNota(
          id: widget.notaId,
          reason: reasonController.text,
        );
        _showSuccess('Open nota berhasil dibatalkan');
        Navigator.pop(context, true);
      } catch (e) {
        _showError('Gagal membatalkan nota: $e');
      } finally {
        setState(() => _isLoading = false);
      }
    }

    reasonController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Detail Open Nota',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryCyan,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body:
          _isLoading && _nota == null
              ? _buildLoadingState()
              : _nota == null
              ? _buildEmptyState()
              : Stack(
                children: [
                  RefreshIndicator(
                    onRefresh: _loadDetail,
                    color: Colors.cyan,
                    backgroundColor: Colors.white, // Background spinner
                    strokeWidth: 3.0,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildHeaderCard(),
                          const SizedBox(height: 16),
                          _buildItemsCard(),
                          const SizedBox(height: 16),
                          if (_nota!.payments.isNotEmpty)
                            _buildPaymentHistoryCard(),
                          if (_nota!.payments.isNotEmpty)
                            const SizedBox(height: 16),
                          _buildSummaryCard(),
                          const SizedBox(height: 120),
                        ],
                      ),
                    ),
                  ),
                  if (_isLoading)
                    Container(
                      color: Colors.black26,
                      child: const Center(
                        child: CircularProgressIndicator(
                          color: primaryCyan,
                          strokeWidth: 3,
                        ),
                      ),
                    ),
                ],
              ),
      bottomNavigationBar: _nota != null ? _buildBottomActions() : null,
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
            'Memuat detail open nota...',
            style: TextStyle(color: Colors.grey[600], fontSize: 14),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.red[50],
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.error_outline, size: 80, color: Colors.red[300]),
          ),
          const SizedBox(height: 24),
          Text(
            'Data Tidak Ditemukan',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.red[700],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Detail open nota tidak dapat dimuat',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    final nota = _nota!;
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with status
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF59E0B).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.receipt_long_rounded,
                  color: Colors.orange[700],
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    nota.transactionCode,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'OPEN',
                    style: TextStyle(
                      color: Colors.orange[800],
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (nota.customerName != null)
                  _buildInfoRow(
                    Icons.person_outline,
                    'Customer',
                    nota.customerName!,
                  ),
                if (nota.customerName != null) const SizedBox(height: 12),
                if (nota.tableNumber != null)
                  _buildInfoRow(
                    Icons.table_restaurant_outlined,
                    'Nomor Meja',
                    nota.tableNumber!,
                  ),
                if (nota.tableNumber != null) const SizedBox(height: 12),
                _buildInfoRow(
                  Icons.access_time_outlined,
                  'Dibuka',
                  dateFormat.format(nota.openedAt),
                ),
                if (nota.openedBy != null) const SizedBox(height: 12),
                if (nota.openedBy != null)
                  _buildInfoRow(
                    Icons.badge_outlined,
                    'Kasir',
                    nota.openedBy!.name,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItemsCard() {
    final nota = _nota!;
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF3B82F6).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  color: const Color(0xFF3B82F6),
                  size: 20,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Items',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF3B82F6),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children:
                  nota.items.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: primaryCyan.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${item.quantity.toStringAsFixed(0)}x',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                                color: primaryCyan,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "${item.product.namaProduct} ${item.variant?.variantName ?? ""}",
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (item.variant != null)
                                  Text(
                                    item.variant?.variantName ?? "-",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            item.subtotal != 0
                                ? currencyFormat.format(item.subtotal)
                                : 'Gratis (buy x get y)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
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
    );
  }

  Widget _buildPaymentHistoryCard() {
    final nota = _nota!;
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    final dateFormat = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF10B981).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.payments_outlined,
                  color: const Color(0xFF10B981),
                  size: 20,
                ),
                const SizedBox(width: 12),
                const Text(
                  'Riwayat Pembayaran',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF10B981),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children:
                  nota.payments.map((payment) {
                    final paymentColor = _getPaymentTypeColor(
                      payment.paymentType,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: paymentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              _getPaymentIcon(payment.paymentMethod),
                              size: 20,
                              color: paymentColor,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  payment.paymentTypeLabel,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '${payment.paymentMethodLabel} • ${dateFormat.format(payment.paidAt)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            currencyFormat.format(payment.amount),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: paymentColor,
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
    );
  }

  Widget _buildSummaryCard() {
    final nota = _nota!;
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    Color progressColor;
    if (nota.paymentProgress < 50) {
      progressColor = Colors.red;
    } else if (nota.paymentProgress < 80) {
      progressColor = const Color(0xFFF59E0B);
    } else {
      progressColor = const Color(0xFF10B981);
    }

    return Container(
      decoration: BoxDecoration(
        color: primaryCyan.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryCyan.withOpacity(0.3), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.calculate_outlined, color: primaryCyan, size: 20),
                const SizedBox(width: 8),
                const Text(
                  'Ringkasan Pembayaran',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: primaryCyan,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              'Subtotal Tagihan',
              currencyFormat.format(nota.subtotal),
              isBold: true,
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Discount',
              currencyFormat.format(nota.discount),
              isBold: true,
              color: const Color(0xFF10B981),
            ),
            const SizedBox(height: 12),
            if (nota.taxAmount > 0) ...[
              _buildSummaryRow(
                'Pajak',
                currencyFormat.format(nota.taxAmount),
                isBold: true,
                color: const Color(0xFF10B981),
              ),
              const SizedBox(height: 12),
            ],
            if (nota.serviceChargeAmount > 0) ...[
              _buildSummaryRow(
                'Pajak',
                currencyFormat.format(nota.serviceChargeAmount),
                isBold: true,
                color: const Color(0xFF10B981),
              ),
              const SizedBox(height: 12),
            ],
            Divider(height: 1, color: Colors.grey[300]),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Total Tagihan',
              currencyFormat.format(nota.totalAmount),
              isBold: true,
              fontSize: 16,
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey[300]),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Terbayar',
              currencyFormat.format(nota.amountPaid),
              color: const Color(0xFF10B981),
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Sisa Bayar',
              currencyFormat.format(nota.remainingPayment),
              color: Colors.red,
              isBold: true,
              fontSize: 18,
            ),
            const SizedBox(height: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress Pembayaran',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      '${nota.paymentProgress.toStringAsFixed(1)}%',
                      style: TextStyle(
                        fontSize: 12,
                        color: progressColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: nota.paymentProgress / 100,
                    minHeight: 12,
                    backgroundColor: Colors.grey[300],
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value, {
    Color? color,
    bool isBold = false,
    double? fontSize,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize ?? 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize ?? 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Edit Items Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isLoading ? null : _editItems,
              icon: const Icon(Icons.edit_rounded, size: 18),
              label: const Text(
                'Edit Items',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: primaryCyan,
                side: const BorderSide(color: primaryCyan, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Action Buttons Row
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _isLoading ? null : _cancelNota,
                  icon: const Icon(Icons.cancel_rounded, size: 18),
                  label: const Text(
                    'Batal',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red, width: 2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _addPayment,
                  icon: const Icon(Icons.payment_rounded, size: 18),
                  label: const Text(
                    'Bayar',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF59E0B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _closeNota,
                  icon: const Icon(Icons.check_circle_rounded, size: 18),
                  label: const Text(
                    'Tutup',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF10B981),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getPaymentTypeColor(String type) {
    switch (type) {
      case 'down_payment':
        return const Color(0xFF3B82F6);
      case 'installment':
        return const Color(0xFFF59E0B);
      case 'final_payment':
        return const Color(0xFF10B981);
      default:
        return Colors.grey;
    }
  }

  IconData _getPaymentIcon(String method) {
    switch (method) {
      case 'cash':
        return Icons.money_rounded;
      case 'bank_transfer':
        return Icons.account_balance_rounded;
      case 'e_wallet':
        return Icons.account_balance_wallet_rounded;
      case 'qris_static':
        return Icons.qr_code_rounded;
      case 'qris_dynamic':
        return Icons.qr_code_rounded;
      default:
        return Icons.payment_rounded;
    }
  }
}

// Add Payment Dialog
class AddPaymentDialog extends StatefulWidget {
  final double remainingAmount;
  final PaymentMethodService paymentMethodService;

  const AddPaymentDialog({
    Key? key,
    required this.remainingAmount,
    required this.paymentMethodService,
  }) : super(key: key);

  @override
  State<AddPaymentDialog> createState() => _AddPaymentDialogState();
}

class _AddPaymentDialogState extends State<AddPaymentDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  List<PaymentMethod> _availablePaymentMethods = [];
  PaymentMethod? _selectedPaymentMethod;
  bool _loadingMethods = true;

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
          SnackBar(content: Text('Gagal memuat metode pembayaran: $e')),
        );
      }
    }
  }

  Future<void> _submitPayment() async {
    if (!_formKey.currentState!.validate()) return;

    final cleanValue = _amountController.text.replaceAll('.', '');
    final amount = double.parse(cleanValue);

    // Handle QRIS Static - Show QR then confirm
    if (_selectedPaymentMethod?.type == 'qris_static') {
      final confirmed = await _showQrisStaticDialog();
      if (confirmed == true && mounted) {
        Navigator.pop(context, {
          'amount': amount,
          'payment_method_id': _selectedPaymentMethod!.id,
        });
      }
      return;
    }

    // Handle QRIS Dynamic - Generate QR via Midtrans
    if (_selectedPaymentMethod?.type == 'qris_dynamic') {
      // TODO: Implement QRIS Dynamic flow
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QRIS Dynamic belum diimplementasikan')),
        );
      }
      return;
    }

    // Handle Bank Transfer - Show bank details then confirm
    if (_selectedPaymentMethod?.type == 'bank_transfer') {
      final confirmed = await _showBankTransferDialog();
      if (confirmed == true && mounted) {
        Navigator.pop(context, {
          'amount': amount,
          'payment_method_id': _selectedPaymentMethod!.id,
        });
      }
      return;
    }

    // Cash or other methods - Direct submit
    if (mounted) {
      Navigator.pop(context, {
        'amount': amount,
        'payment_method_id': _selectedPaymentMethod!.id,
      });
    }
  }

  Future<bool?> _showQrisStaticDialog() async {
    final qrImage = _selectedPaymentMethod?.qrImage;

    if (qrImage == null || qrImage.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('QR Code tidak tersedia')));
      }
      return false;
    }

    return await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('QRIS'),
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
                  'Jumlah: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(double.parse(_amountController.text.replaceAll('.', '')))}',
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

  Future<bool?> _showBankTransferDialog() async {
    final method = _selectedPaymentMethod!;
    final amount = double.parse(_amountController.text.replaceAll('.', ''));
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
            child: Text('Tambah Pembayaran', style: TextStyle(fontSize: 18)),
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
                      // Amount Field
                      TextFormField(
                        controller: _amountController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: 'Jumlah',
                          prefixText: 'Rp ',
                          helperText:
                              'Maks: ${NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(widget.remainingAmount)}',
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
                          if (amount > widget.remainingAmount) {
                            return 'Melebihi sisa tagihan';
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

                      // Info for specific payment types
                      if (_selectedPaymentMethod != null) ...[
                        const SizedBox(height: 16),
                        _buildPaymentMethodInfo(_selectedPaymentMethod!),
                      ],
                    ],
                  ),
                ),
              ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
        ),
        ElevatedButton(
          onPressed: _availablePaymentMethods.isEmpty ? null : _submitPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
          ),
          child: const Text('Simpan'),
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
    super.dispose();
  }
}

// // Payment Method Dialog
// class PaymentMethodDialog extends StatefulWidget {
//   @override
//   State<PaymentMethodDialog> createState() => _PaymentMethodDialogState();
// }

// class _PaymentMethodDialogState extends State<PaymentMethodDialog> {
//   String _paymentMethod = 'cash';
//   String? _bank;
//   String? _ewalletType;
//   final _refController = TextEditingController();

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//       title: Row(
//         children: [
//           Container(
//             padding: const EdgeInsets.all(8),
//             decoration: BoxDecoration(
//               color: const Color(0xFF3B82F6).withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(
//               Icons.payment_rounded,
//               color: Color(0xFF3B82F6),
//               size: 24,
//             ),
//           ),
//           const SizedBox(width: 12),
//           const Expanded(
//             child: Text('Metode Pembayaran', style: TextStyle(fontSize: 18)),
//           ),
//         ],
//       ),
//       content: SingleChildScrollView(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             DropdownButtonFormField<String>(
//               value: _paymentMethod,
//               decoration: const InputDecoration(
//                 labelText: 'Metode',
//                 border: OutlineInputBorder(),
//               ),
//               items: const [
//                 DropdownMenuItem(value: 'cash', child: Text('Cash')),
//                 DropdownMenuItem(
//                   value: 'bank_transfer',
//                   child: Text('Transfer Bank'),
//                 ),
//                 DropdownMenuItem(value: 'e_wallet', child: Text('E-Wallet')),
//                 DropdownMenuItem(value: 'qris', child: Text('QRIS')),
//               ],
//               onChanged: (value) => setState(() => _paymentMethod = value!),
//             ),
//             if (_paymentMethod == 'bank_transfer') ...[
//               const SizedBox(height: 16),
//               TextFormField(
//                 decoration: const InputDecoration(
//                   labelText: 'Nama Bank',
//                   border: OutlineInputBorder(),
//                 ),
//                 onChanged: (value) => _bank = value,
//               ),
//             ],
//             if (_paymentMethod == 'e_wallet') ...[
//               const SizedBox(height: 16),
//               TextFormField(
//                 decoration: const InputDecoration(
//                   labelText: 'Jenis E-Wallet',
//                   border: OutlineInputBorder(),
//                 ),
//                 onChanged: (value) => _ewalletType = value,
//               ),
//             ],
//             if (_paymentMethod != 'cash') ...[
//               const SizedBox(height: 16),
//               TextFormField(
//                 controller: _refController,
//                 decoration: const InputDecoration(
//                   labelText: 'Nomor Referensi',
//                   border: OutlineInputBorder(),
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//       actions: [
//         TextButton(
//           onPressed: () => Navigator.pop(context),
//           child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
//         ),
//         ElevatedButton(
//           onPressed: () {
//             Navigator.pop(context, {
//               'payment_method': _paymentMethod,
//               'bank': _bank,
//               'ewallet_type': _ewalletType,
//               'reference_number':
//                   _refController.text.isEmpty ? null : _refController.text,
//             });
//           },
//           style: ElevatedButton.styleFrom(
//             backgroundColor: const Color(0xFF3B82F6),
//             foregroundColor: Colors.white,
//           ),
//           child: const Text('Lanjutkan'),
//         ),
//       ],
//     );
//   }

//   @override
//   void dispose() {
//     _refController.dispose();
//     super.dispose();
//   }
// }

class CloseNotaPaymentDialog extends StatefulWidget {
  final double remainingAmount;
  final PaymentMethodService paymentMethodService;

  const CloseNotaPaymentDialog({
    Key? key,
    required this.remainingAmount,
    required this.paymentMethodService,
  }) : super(key: key);

  @override
  State<CloseNotaPaymentDialog> createState() => _CloseNotaPaymentDialogState();
}

class _CloseNotaPaymentDialogState extends State<CloseNotaPaymentDialog> {
  List<PaymentMethod> _availablePaymentMethods = [];
  PaymentMethod? _selectedPaymentMethod;
  bool _loadingMethods = true;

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
    }
  }

  Future<void> _submitPayment() async {
    // Handle QRIS Static
    if (_selectedPaymentMethod?.type == 'qris_static') {
      final confirmed = await _showQrisStaticDialog();
      if (confirmed == true && mounted) {
        Navigator.pop(context, {
          'payment_method_id': _selectedPaymentMethod!.id,
        });
      }
      return;
    }

    // Handle QRIS Dynamic
    if (_selectedPaymentMethod?.type == 'qris_dynamic') {
      // TODO: Implement QRIS Dynamic
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('QRIS Dynamic belum diimplementasikan')),
        );
      }
      return;
    }

    // Handle Bank Transfer
    if (_selectedPaymentMethod?.type == 'bank_transfer') {
      final confirmed = await _showBankTransferDialog();
      if (confirmed == true && mounted) {
        Navigator.pop(context, {
          'payment_method_id': _selectedPaymentMethod!.id,
        });
      }
      return;
    }

    // Cash or other methods
    if (mounted) {
      Navigator.pop(context, {'payment_method_id': _selectedPaymentMethod!.id});
    }
  }

  Future<bool?> _showQrisStaticDialog() async {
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
            title: const Text('QRIS - Pelunasan'),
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
                  'Jumlah: ${currencyFormat.format(widget.remainingAmount)}',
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

  Future<bool?> _showBankTransferDialog() async {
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
                  currencyFormat.format(widget.remainingAmount),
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
              Icons.check_circle_rounded,
              color: Color(0xFF10B981),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Text('Pelunasan Open Nota', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
      content:
          _loadingMethods
              ? const Center(child: CircularProgressIndicator())
              : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.amber[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.amber.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sisa Bayar:',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          currencyFormat.format(widget.remainingAmount),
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
                  else ...[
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
                                  Icon(_getIconForType(method.type), size: 20),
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
                    if (_selectedPaymentMethod != null) ...[
                      const SizedBox(height: 16),
                      _buildPaymentMethodInfo(_selectedPaymentMethod!),
                    ],
                  ],
                ],
              ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
        ),
        ElevatedButton(
          onPressed: _availablePaymentMethods.isEmpty ? null : _submitPayment,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF10B981),
            foregroundColor: Colors.white,
          ),
          child: const Text('Tutup Nota'),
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
}
