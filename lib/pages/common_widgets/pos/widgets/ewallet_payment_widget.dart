import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/pages/common_widgets/pos/pos.dart';
import 'package:pos/services/open_nota_services.dart';
import 'package:pos/services/transaksi_services.dart';
import 'package:pos/utils/formatter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class EWalletPayment extends StatefulWidget {
  final Map<String, dynamic> paymentData;
  final bool isOpenNota;
  final int? paymentId;

  const EWalletPayment({
    Key? key,
    required this.paymentData,
    this.isOpenNota = false,
    this.paymentId,
  }) : super(key: key);

  @override
  State<EWalletPayment> createState() => _EWalletPaymentState();
}

class _EWalletPaymentState extends State<EWalletPayment> {
  final TransaksiServices _transaksiServices = TransaksiServices();
  final OpenNotaService _openNotaService = OpenNotaService();

  Timer? _statusCheckTimer;
  String _statusMessage = 'Menunggu pembayaran...';

  @override
  void initState() {
    super.initState();
    _startStatusChecker();
    // Auto open payment URL if available
    _openPaymentUrl();
  }

  void _openPaymentUrl() async {
    final url = widget.paymentData['payment']['payment_url'];
    if (url != null && await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      debugPrint('Tidak bisa membuka URL: $url');
    }
  }

  @override
  void dispose() {
    _statusCheckTimer?.cancel();
    super.dispose();
  }

  void _startStatusChecker() {
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 5), (
      timer,
    ) async {
      String status;

      try {
        if (widget.isOpenNota && widget.paymentId != null) {
          final result = await _openNotaService.checkPaymentStatus(
            widget.paymentId!,
          );
          final paymentData = result['data']['payment'];
          status = paymentData['status'] ?? 'pending';
        } else {
          final transactionCode =
              widget.paymentData['transaction']['transaction_code'];
          status = await _transaksiServices.checkPaymentStatus(transactionCode);
        }

        if (status == 'completed' || status == 'settlement') {
          timer.cancel();
          if (mounted) {
            _showSuccessAndNavigate();
          }
        } else if (status == 'expired' ||
            status == 'cancelled' ||
            status == 'failed') {
          timer.cancel();
          setState(() {
            _statusMessage =
                status == 'failed'
                    ? 'Pembayaran gagal'
                    : 'Pembayaran dibatalkan';
          });
        } else if (status == 'pending') {
          setState(() {
            _statusMessage = 'Menunggu pembayaran...';
          });
        }
      } catch (e) {
        print('Exception in E-Wallet status checker: $e');
      }
    });
  }

  void _showSuccessAndNavigate() async {
    if (widget.isOpenNota) {
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 64),
                  const SizedBox(height: 16),
                  const Text(
                    'Pembayaran Berhasil!',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Pembayaran cicilan telah dikonfirmasi'),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pop(true);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
      );
    } else {
      final posController = Provider.of<PosController>(context, listen: false);
      posController.clearCart();
      posController.resetAfterTransaction();

      await showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 64),
                  const SizedBox(height: 16),
                  const Text(
                    'Pembayaran Berhasil!',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text('Transaksi telah dikonfirmasi'),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const Pos()),
                      (route) => route.isFirst,
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('OK'),
                ),
              ],
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final paymentInfo = widget.paymentData['payment_info'];
    final amount = paymentInfo['gross_amount'];
    final ewalletType =
        paymentInfo['ewallet_type']?.toString().toUpperCase() ?? 'E-WALLET';

    return Scaffold(
      appBar: AppBar(
        title: const Text('E-Wallet Payment'),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Status Message
              if (_statusMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 24),
                  decoration: BoxDecoration(
                    color:
                        _statusMessage.contains('Menunggu')
                            ? Colors.orange[50]
                            : Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusMessage,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color:
                          _statusMessage.contains('Menunggu')
                              ? Colors.orange[900]
                              : Colors.red[900],
                    ),
                  ),
                ),

              // Icon
              Icon(
                Icons.account_balance_wallet,
                size: 80,
                color: Colors.orange,
              ),
              const SizedBox(height: 24),

              // E-Wallet Type
              Text(
                ewalletType,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),

              // Amount
              Text(
                formatter(amount),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),

              const SizedBox(height: 32),

              // Loading indicator
              if (_statusMessage.contains('Menunggu'))
                Column(
                  children: [
                    CircularProgressIndicator(color: Colors.orange),
                    const SizedBox(height: 16),
                    Text(
                      'Menunggu pembayaran...\nSilakan selesaikan di aplikasi ${ewalletType.toLowerCase()}',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ],
                ),

              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _openPaymentUrl,
                child: const Text('Bayar Sekarang'),
              ),
              const SizedBox(height: 32),

              // Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: Column(
                  children: [
                    Icon(Icons.info_outline, color: Colors.orange[700]),
                    const SizedBox(height: 8),
                    Text(
                      widget.isOpenNota
                          ? 'Halaman akan otomatis kembali setelah pembayaran berhasil'
                          : 'Status pembayaran akan otomatis terupdate',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: Colors.orange[900]),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
