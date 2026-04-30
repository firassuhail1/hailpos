import 'dart:async';
import 'package:flutter/material.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/pages/common_widgets/pos/pos.dart';
import 'package:pos/services/open_nota_services.dart';
import 'package:pos/services/transaksi_services.dart';
import 'package:pos/utils/formatter.dart';
import 'package:provider/provider.dart';

class QRISPayment extends StatefulWidget {
  final Map<String, dynamic> paymentData;
  final bool isOpenNota;
  final int? paymentId;

  const QRISPayment({
    Key? key,
    required this.paymentData,
    this.isOpenNota = false,
    this.paymentId,
  }) : super(key: key);

  @override
  State<QRISPayment> createState() => _QRISPaymentState();
}

class _QRISPaymentState extends State<QRISPayment> {
  final TransaksiServices _transaksiServices = TransaksiServices();
  final OpenNotaService _openNotaService = OpenNotaService();

  Timer? _statusCheckTimer;
  Timer? _countdownTimer;
  Duration _timeRemaining = Duration.zero;
  String _statusMessage = 'Menunggu pembayaran...';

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
          _statusMessage = 'QR Code expired';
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
                    ? 'QR Code expired'
                    : status == 'failed'
                    ? 'Pembayaran gagal'
                    : 'Pembayaran dibatalkan';
          });
        } else if (status == 'pending') {
          setState(() {
            _statusMessage = 'Menunggu pembayaran...';
          });
        }
      } catch (e) {
        print('Exception in QRIS status checker: $e');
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
                        ? 'Pembayaran cicilan akan dibatalkan.'
                        : 'Transaksi akan dibatalkan.',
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
          title: const Text('QRIS Payment'),
          backgroundColor: Colors.purple[700],
          foregroundColor: Colors.white,
        ),
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Status indicator
                if (_statusMessage.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(
                      color:
                          _statusMessage.contains('Menunggu')
                              ? Colors.purple[50]
                              : Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            _statusMessage.contains('Menunggu')
                                ? Colors.purple.shade200
                                : Colors.orange.shade200,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _statusMessage.contains('Menunggu')
                              ? Icons.qr_code_scanner
                              : Icons.warning,
                          color:
                              _statusMessage.contains('Menunggu')
                                  ? Colors.purple[700]
                                  : Colors.orange[700],
                        ),
                        const SizedBox(width: 12),
                        Text(
                          _statusMessage,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color:
                                _statusMessage.contains('Menunggu')
                                    ? Colors.purple[900]
                                    : Colors.orange[900],
                          ),
                        ),
                      ],
                    ),
                  ),

                // QR Code
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Image.network(
                    paymentInfo['qr_code'],
                    width: 250,
                    height: 250,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: 250,
                        height: 250,
                        color: Colors.grey[300],
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error, size: 48, color: Colors.red),
                            SizedBox(height: 8),
                            Text('Gagal memuat QR Code'),
                          ],
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        width: 250,
                        height: 250,
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 24),

                // Amount
                Text(
                  formatter(amount),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.purple[700],
                  ),
                ),

                const SizedBox(height: 16),

                // Countdown
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Waktu: $formattedTime',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color:
                          _timeRemaining.inMinutes < 10
                              ? Colors.red
                              : Colors.orange[900],
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // Instructions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple.shade200),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.info_outline, color: Colors.purple[700]),
                      const SizedBox(height: 8),
                      Text(
                        'Scan QR Code di atas menggunakan aplikasi pembayaran favorit Anda',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.purple[900],
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        widget.isOpenNota
                            ? 'Status akan otomatis terupdate setelah pembayaran berhasil'
                            : 'Transaksi akan dikonfirmasi otomatis',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
