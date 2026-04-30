import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/pages/common_widgets/pos/pos.dart';
import 'package:pos/services/open_nota_services.dart';
import 'package:pos/services/transaksi_services.dart';
import 'package:pos/utils/formatter.dart';
import 'package:provider/provider.dart';

class BankTransferPayment extends StatefulWidget {
  final Map<String, dynamic> paymentData;
  final bool isOpenNota; // NEW - Flag untuk Open Nota
  final int? paymentId; // NEW - Payment ID untuk Open Nota

  const BankTransferPayment({
    Key? key,
    required this.paymentData,
    this.isOpenNota = false,
    this.paymentId,
  }) : super(key: key);

  @override
  State<BankTransferPayment> createState() => _BankTransferPaymentState();
}

class _BankTransferPaymentState extends State<BankTransferPayment> {
  final TransaksiServices _transaksiServices = TransaksiServices();
  final OpenNotaService _openNotaService = OpenNotaService();

  Timer? _statusCheckTimer;
  Timer? _countdownTimer;
  Duration _timeRemaining = Duration.zero;
  String _statusMessage = '';

  @override
  void initState() {
    super.initState();
    _calculateTimeRemaining();
    _startCountdown();
    _startStatusChecker();
  }

  @override
  void dispose() {
    _statusCheckTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  void _calculateTimeRemaining() {
    try {
      final expiryTime = DateTime.parse(
        widget.paymentData['payment_info']['expiry_time'],
      );
      setState(() {
        _timeRemaining = expiryTime.difference(DateTime.now());
      });
    } catch (e) {
      // Default 1 hour
      setState(() {
        _timeRemaining = const Duration(hours: 1);
      });
    }
  }

  void _startCountdown() {
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining.inSeconds > 0) {
        setState(() {
          _timeRemaining = _timeRemaining - const Duration(seconds: 1);
        });
      } else {
        timer.cancel();
        setState(() {
          _statusMessage = 'Pembayaran expired';
        });
      }
    });
  }

  void _startStatusChecker() {
    _statusCheckTimer = Timer.periodic(const Duration(seconds: 5), (
      timer,
    ) async {
      String status;

      try {
        // ✅ CONDITIONAL: Bedakan check status antara POS dan Open Nota
        if (widget.isOpenNota) {
          // OPEN NOTA: Check payment record status
          final result = await _openNotaService.checkPaymentStatus(
            widget.paymentId!,
          );
          final paymentData = result['data']['payment'];
          status = paymentData['status'] ?? 'pending';
        } else {
          // REGULAR POS: Check transaction status
          final transactionCode =
              widget.paymentData['transaction']['transaction_code'];
          status = await _transaksiServices.checkPaymentStatus(transactionCode);
        }

        // Handle status response
        if (status == 'completed' || status == 'settlement') {
          timer.cancel();
          _countdownTimer?.cancel();

          if (mounted) {
            _showSuccessAndNavigate();
          }
        } else if (status == 'expired' ||
            status == 'cancelled' ||
            status == 'failed') {
          timer.cancel();
          setState(() {
            _statusMessage =
                status == 'expired'
                    ? 'Pembayaran expired'
                    : status == 'failed'
                    ? 'Pembayaran gagal'
                    : 'Pembayaran dibatalkan';
          });
        } else if (status == 'pending') {
          setState(() {
            _statusMessage = 'Menunggu pembayaran...';
          });
        } else if (status == 'error') {
          // Jangan cancel timer, coba lagi di iteration berikutnya
          print('Error checking payment status, will retry...');
        }
      } catch (e) {
        print('Exception in status checker: $e');
        // Jangan cancel timer, biarkan retry
      }
    });
  }

  void _showSuccessAndNavigate() async {
    // ✅ CONDITIONAL NAVIGATION: Bedakan behavior POS vs Open Nota
    if (widget.isOpenNota) {
      // OPEN NOTA: Tidak clear cart, pop dengan result true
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
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(
                      context,
                    ).pop(true); // Return true ke Open Nota detail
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
      // REGULAR POS: Clear cart dan navigate ke POS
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

  void _copyToClipboard() {
    final vaNumber = widget.paymentData['payment_info']['va_number'];
    Clipboard.setData(ClipboardData(text: vaNumber));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Nomor VA berhasil disalin'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paymentInfo = widget.paymentData['payment_info'];

    final vaNumber = paymentInfo['va_number'];
    final bank = paymentInfo['bank'].toString().toUpperCase();
    final amount = paymentInfo['gross_amount'];

    String formattedTime =
        _timeRemaining.inSeconds > 0
            ? "${_timeRemaining.inHours.toString().padLeft(2, '0')}:${(_timeRemaining.inMinutes % 60).toString().padLeft(2, '0')}:${(_timeRemaining.inSeconds % 60).toString().padLeft(2, '0')}"
            : "Expired";

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop) {
          final shouldPop = await showDialog<bool>(
            context: context,
            builder:
                (context) => AlertDialog(
                  title: const Text('Batalkan Pembayaran?'),
                  content: Text(
                    widget.isOpenNota
                        ? 'Pembayaran cicilan akan dibatalkan jika Anda keluar dari halaman ini.'
                        : 'Transaksi akan dibatalkan jika Anda keluar dari halaman ini.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Tetap di sini'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(true),
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Batalkan'),
                    ),
                  ],
                ),
          );

          if (shouldPop == true && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Transfer Bank'),
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Status Message
              if (_statusMessage.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color:
                        _statusMessage.contains('Berhasil') ||
                                _statusMessage.contains('Menunggu')
                            ? Colors.blue.shade100
                            : Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusMessage,
                    style: TextStyle(
                      color:
                          _statusMessage.contains('Berhasil') ||
                                  _statusMessage.contains('Menunggu')
                              ? Colors.blue.shade900
                              : Colors.orange.shade900,
                      fontWeight: FontWeight.w600,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              const SizedBox(height: 20),

              // Bank Logo
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.account_balance,
                      size: 48,
                      color: Colors.blue.shade700,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      bank,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue.shade900,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Amount
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        widget.isOpenNota
                            ? 'Jumlah Pembayaran'
                            : 'Total Pembayaran',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Rp ${formatter(num.parse(amount.toString()))}",
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // VA Number
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200, width: 2),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Nomor Virtual Account',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            vaNumber,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy),
                      color: Colors.blue,
                      onPressed: _copyToClipboard,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Countdown
              Card(
                color: Colors.orange.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text(
                        'Selesaikan Pembayaran Dalam',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formattedTime,
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color:
                              _timeRemaining.inMinutes < 10
                                  ? Colors.red
                                  : Colors.orange.shade900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // Instructions
              const Text(
                'Cara Pembayaran',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              _buildInstruction('1', 'Buka aplikasi mobile banking atau ATM'),
              _buildInstruction('2', 'Pilih menu Transfer ke Virtual Account'),
              _buildInstruction('3', 'Masukkan nomor Virtual Account di atas'),
              _buildInstruction('4', 'Pastikan nominal sesuai'),
              _buildInstruction('5', 'Selesaikan pembayaran'),

              const SizedBox(height: 24),

              // Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.isOpenNota
                            ? 'Status pembayaran akan otomatis terupdate. Anda akan kembali ke halaman detail setelah pembayaran berhasil.'
                            : 'Status pembayaran akan otomatis terupdate setelah pembayaran berhasil',
                        style: const TextStyle(fontSize: 12),
                      ),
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

  Widget _buildInstruction(String number, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: Colors.blue,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                number,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(text, style: const TextStyle(fontSize: 14)),
            ),
          ),
        ],
      ),
    );
  }
}
