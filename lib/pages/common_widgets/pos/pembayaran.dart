import 'dart:io';
import 'package:another_flushbar/flushbar.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/controller/pos_controller.dart';
import 'package:pos/models/CartItems.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/PaymentMethod.dart';
import 'package:pos/pages/common_widgets/open_nota/create_open_nota.dart';
import 'package:pos/pages/common_widgets/pos/widgets/credit_dialog.dart';
import 'package:pos/pages/common_widgets/pos/widgets/payment_success_widget.dart';
import 'package:pos/pages/common_widgets/pos/widgets/qris_payment_widget.dart';
import 'package:pos/services/payment_method_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/services/transaksi_services.dart';
import 'package:pos/utils/print/receipt_layout_config.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:pos/utils/showdialog.dart';
import 'package:pos/widgets/pengaturan/pengaturan_printer.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:provider/provider.dart';

class Pembayaran extends StatefulWidget {
  final List<CartItems>? cartItems;
  final double totalAmount;
  final String customerName;
  final String? customerId;

  const Pembayaran({
    Key? key,
    this.cartItems,
    required this.totalAmount,
    required this.customerName,
    this.customerId,
  }) : super(key: key);

  @override
  _PembayaranState createState() => _PembayaranState();
}

class _PembayaranState extends State<Pembayaran> {
  final MainServices services = MainServices();
  final TransaksiServices transaksiServices = TransaksiServices();
  final PaymentMethodService paymentMethodService = PaymentMethodService();
  final TextEditingController _cashController = TextEditingController();
  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'id',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // State
  List<PaymentMethod> _availablePaymentMethods = [];
  PaymentMethod? _selectedPaymentMethod;
  bool _loadingMethods = true;

  double _cashAmount = 0;
  double _changeAmount = 0;
  bool _isPaymentValid = false;
  bool _processingPayment = false;

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
    _cashController.addListener(_calculateChange);
  }

  @override
  void dispose() {
    _cashController.removeListener(_calculateChange);
    _cashController.dispose();
    super.dispose();
  }

  // Load payment methods dari backend
  // Future<void> _loadPaymentMethods() async {
  //   if (!mounted) return;

  //   setState(() => _loadingMethods = true);
  //   try {
  //     final methods = await paymentMethodService.getActivePaymentMethods();

  //     if (!mounted) return;

  //     setState(() {
  //       _availablePaymentMethods = methods;
  //       _loadingMethods = false;

  //       if (methods.isNotEmpty) {
  //         // Cari tipe 'cash' untuk default, jika tidak ada ambil index pertama
  //         _selectedPaymentMethod = methods.firstWhere(
  //           (m) => m.type == 'cash',
  //           orElse: () => methods.first,
  //         );
  //       }
  //     });
  //   } catch (e) {
  //     if (!mounted) return;
  //     setState(() => _loadingMethods = false);
  //     // Error ini hampir tidak akan muncul karena sudah ada fallback database lokal
  //     _showErrorMessage('Gagal memuat metode pembayaran');
  //   }
  // }

  Future<void> _loadPaymentMethods() async {
    if (!mounted) return;
    setState(() => _loadingMethods = true);

    try {
      final methods = await paymentMethodService.getActivePaymentMethods(
        onRefresh: (freshMethods) {
          // Dipanggil otomatis setelah sync server selesai
          if (!mounted) return;
          setState(() {
            _availablePaymentMethods = freshMethods;
            final stillExists = freshMethods.any(
              (m) => m.id == _selectedPaymentMethod?.id,
            );
            if (!stillExists && freshMethods.isNotEmpty) {
              _selectedPaymentMethod = freshMethods.firstWhere(
                (m) => m.type == 'cash',
                orElse: () => freshMethods.first,
              );
            }
          });
        },
      );

      if (!mounted) return;
      setState(() {
        _availablePaymentMethods = methods;
        _loadingMethods = false;
        if (methods.isNotEmpty) {
          _selectedPaymentMethod = methods.firstWhere(
            (m) => m.type == 'cash',
            orElse: () => methods.first,
          );
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMethods = false);
    }
  }

  void _calculateChange() {
    if (!mounted) return;

    if (_cashController.text.isEmpty) {
      setState(() {
        _cashAmount = 0;
        _changeAmount = 0;
        _isPaymentValid = false;
      });
      return;
    }

    String cleanText = _cashController.text.replaceAll(RegExp(r'[^0-9]'), '');
    double cashAmount = double.tryParse(cleanText) ?? 0;

    setState(() {
      _cashAmount = cashAmount;
      _changeAmount = cashAmount - widget.totalAmount;
      _isPaymentValid = cashAmount >= widget.totalAmount;
    });
  }

  void _setPaymentAmount(double amount) {
    _cashController.text = formatter(double.parse(amount.toStringAsFixed(0)));
    _calculateChange();
  }

  double bulatkanKeAtas(double nominal, double kelipatan) {
    return ((nominal + kelipatan - 1) ~/ kelipatan) * kelipatan;
  }

  bool _validatePayment() {
    if (_selectedPaymentMethod == null) {
      _showErrorMessage('Pilih metode pembayaran terlebih dahulu');
      return false;
    }

    // Cash validation
    if (_selectedPaymentMethod!.type == 'cash') {
      if (!_isPaymentValid) {
        _showErrorMessage('Jumlah uang kurang dari total pembayaran');
        return false;
      }
      return true;
    }

    // Bank transfer validation
    if (_selectedPaymentMethod!.type == 'bank_transfer') {
      return true;
    }

    // QRIS validation
    if (_selectedPaymentMethod!.type == 'qris_static' ||
        _selectedPaymentMethod!.type == 'qris_dynamic') {
      return true;
    }

    return true;
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;

    Flushbar(
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: Colors.orange.shade600,
      icon: const Icon(Icons.warning, color: Colors.white),
      duration: const Duration(seconds: 2),
      messageText: Text(message, style: const TextStyle(color: Colors.white)),
    ).show(context);
  }

  void _showSuccessMessage(String message) {
    if (!mounted) return;

    Flushbar(
      flushbarPosition: FlushbarPosition.TOP,
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: Colors.green.shade600,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: const Duration(seconds: 2),
      messageText: Text(message, style: const TextStyle(color: Colors.white)),
    ).show(context);
  }

  Future<void> _completePayment() async {
    if (!_validatePayment()) return;

    // Confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text('Konfirmasi Pembayaran'),
            content: Text(
              'Apakah Anda yakin ingin memproses pembayaran dengan ${_selectedPaymentMethod!.name}?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.cyan),
                child: const Text(
                  'Ya, Proses',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (confirm != true) return;
    if (!mounted) return;

    setState(() => _processingPayment = true);

    try {
      if (Platform.isAndroid) {
        final status =
            await [
              Permission.bluetoothConnect,
              Permission.bluetoothScan,
            ].request();

        if (status[Permission.bluetoothConnect] != PermissionStatus.granted) {
          _showMessage('Izin Bluetooth ditolak', isError: true);
          setState(() => _processingPayment = false);
          return;
        }
      }

      final outlet = await services.getOutlet();

      if (outlet?.printKitchenReceipt == true) {
        final bool isConnected = await PrintBluetoothThermal.connectionStatus;

        if (!isConnected) {
          _showMessage(
            'Printer not connected. Please connect printer first.',
            isError: true,
          );
          setState(() => _processingPayment = false);
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => PengaturanPrinter()));
          return;
        }
      }

      final type = _selectedPaymentMethod!.type;

      final posController = Provider.of<PosController>(context, listen: false);

      if (posController.orderType.value != "dine_in") {
        posController.clearTable();
      }

      // CASH PAYMENT
      if (type == 'cash') {
        await _processCashPayment();
      }
      // QRIS STATIC PAYMENT
      else if (type == 'qris_static') {
        await _processQrisStaticPayment();
      }
      // QRIS DYNAMIC PAYMENT
      else if (type == 'qris_dynamic') {
        await _processQrisDynamicPayment();
      }
      // BANK TRANSFER PAYMENT
      else if (type == 'bank_transfer') {
        await _processBankTransferPayment();
      }
      // KREDIT PAYMENT
      else if (type == 'credit') {
        // Navigator.of(context).pop();
        _handleCreditPayment();
      }
      // OPEN NOTA PAYMENT
      else if (type == 'open_nota') {
        // Navigator.of(context).pop();
        await _handleOpenNota();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() => _processingPayment = false);
      _showErrorMessage('Terjadi kesalahan: $e');
    }
  }

  // CASH: Langsung selesai, update stock immediately
  Future<void> _processCashPayment() async {
    // 1. Ambil data di awal sebelum masuk ke proses async yang lama
    final posController = Provider.of<PosController>(context, listen: false);
    final freeItems = posController.getFreeItems();
    final orderType = posController.orderType;
    final tableNumber = posController.selectedTableNumber;
    final promoDiscount = posController.cartLevelPromoDiscount ?? 0;

    setState(() => _processingPayment = true);

    final result = await transaksiServices.pembayaran(
      widget.customerName,
      widget.customerId,
      orderType,
      tableNumber,
      widget.cartItems,
      freeItems,
      widget.totalAmount,
      _cashAmount,
      _changeAmount,
      promoDiscount,
    );

    // 2. CEK MOUNTED setelah await service
    if (!mounted) return;

    if (result['success']) {
      _showSuccessMessage(
        result['offline']
            ? 'Pembayaran tunai berhasil!'
            : 'Pembayaran tunai berhasil!',
      );

      // 3. Ambil data outlet SEBELUM Navigator menghancurkan context
      final outlet = await services.getOutlet();

      // 4. Jalankan print tanpa menghambat navigasi jika memungkinkan
      // atau await jika memang harus selesai dulu
      await _printKitchenReceipt(result['data']['transaction'], outlet);

      await Future.delayed(const Duration(milliseconds: 500));

      posController.clearCustomer();

      if (!mounted) return;

      // 5. SOLUSI NAVIGASI: Jangan pop berkali-kali secara manual jika ingin ke halaman baru
      // Gunakan pushReplacement agar halaman pembayaran langsung diganti dengan SuccessPage
      // Atau gunakan popUntil

      // Simpan navigator ke variabel agar context tidak dipanggil berulang
      final navigator = Navigator.of(context);

      // Bersihkan stack dan pindah ke halaman sukses
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(
          builder:
              (_) => PaymentSuccessPage(
                transactionData: result['data'],
                cartItems: widget.cartItems!,
                outlet: outlet!,
              ),
        ),
        (route) => route.isFirst, // Sisakan halaman Dashboard saja
      );
    } else {
      if (!mounted) return;
      setState(() => _processingPayment = false);
      _showErrorMessage(result['message'] ?? 'Gagal memproses pembayaran');
    }
  }

  // QRIS STATIC: Show QR image, kasir konfirmasi manual
  Future<void> _processQrisStaticPayment() async {
    // 1. Ambil data awal dari controller sebelum proses async
    final posController = Provider.of<PosController>(context, listen: false);
    final freeItems = posController.getFreeItems();
    final orderType = posController.orderType;
    final tableNumber = posController.selectedTableNumber;
    final cartPromoDiscount = posController.cartLevelPromoDiscount ?? 0;
    final qrImage = _selectedPaymentMethod!.qrImage;

    if (qrImage == null || qrImage.isEmpty) {
      if (!mounted) return;
      setState(() => _processingPayment = false);
      _showErrorMessage('QR Code tidak tersedia');
      return;
    }

    // 2. Tampilkan QR Dialog
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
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
                    errorBuilder:
                        (context, error, stackTrace) => const Icon(
                          Icons.error,
                          size: 100,
                          color: Colors.red,
                        ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Total: ${_currencyFormat.format(widget.totalAmount)}',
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

    if (confirmed != true) {
      if (!mounted) return;
      setState(() => _processingPayment = false);
      return;
    }

    // 3. Eksekusi Pembayaran
    final result = await transaksiServices.processQrisStaticPayment(
      customerName: widget.customerName,
      customerId: widget.customerId,
      orderType: orderType,
      tableNumber: tableNumber,
      cartItems: widget.cartItems!,
      freeItems: freeItems,
      totalAmount: widget.totalAmount,
      paymentMethodId: _selectedPaymentMethod!.id!,
      cartPromoDiscount: cartPromoDiscount,
    );

    if (!mounted) return;

    if (result['success']) {
      _showSuccessMessage(
        result['offline']
            ? 'Pembayaran QRIS berhasil disimpan'
            : 'Pembayaran QRIS berhasil!',
      );

      // Ambil data outlet sebelum navigasi
      final outlet = await services.getOutlet();

      // Cetak struk dapur
      await _printKitchenReceipt(result['data']['transaction'], outlet);

      await Future.delayed(const Duration(milliseconds: 500));

      posController.clearCustomer();

      if (!mounted) return;

      // 4. NAVIGASI AMAN: Bersihkan stack dan ke halaman sukses
      // Gunakan navigator variabel untuk menghindari context null
      final navigator = Navigator.of(context);

      navigator.pushAndRemoveUntil(
        MaterialPageRoute(
          builder:
              (_) => PaymentSuccessPage(
                transactionData: result['data'],
                cartItems: widget.cartItems!,
                outlet: outlet!,
              ),
        ),
        (route) => route.isFirst, // Kembali ke layar utama POS
      );
    } else {
      setState(() => _processingPayment = false);
      _showErrorMessage(result['message'] ?? 'Gagal memproses pembayaran');
    }
  }

  // QRIS DYNAMIC: Generate QR via Midtrans, wait for payment
  Future<void> _processQrisDynamicPayment() async {
    // 1. Ambil data dari provider di awal (Safety first)
    final posController = Provider.of<PosController>(context, listen: false);
    final freeItems = posController.getFreeItems();
    final orderType = posController.orderType;
    final tableNumber = posController.selectedTableNumber;
    final cartPromoDiscount = posController.cartLevelPromoDiscount ?? 0;
    final paymentMethodId = _selectedPaymentMethod!.id!;

    setState(() => _processingPayment = true);

    // 2. Panggil service
    final result = await transaksiServices.processQrisDynamicPayment(
      customerName: widget.customerName,
      customerId: widget.customerId,
      orderType: orderType,
      tableNumber: tableNumber,
      cartItems: widget.cartItems!,
      freeItems: freeItems,
      totalAmount: widget.totalAmount,
      paymentMethod: 'qris_dynamic',
      paymentMethodId: paymentMethodId,
      cartPromoDiscount: cartPromoDiscount,
    );

    // 3. Cek apakah widget masih ada di layar
    if (!mounted) return;

    setState(() => _processingPayment = false);

    // 4. Logika Navigasi
    if (result != null && result['payment_info'] != null) {
      _showSuccessMessage('QR Code berhasil digenerate');

      posController.clearCustomer();

      // Gunakan pushReplacement agar jika user tekan back, tidak kembali ke loading payment
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => QRISPayment(paymentData: result)),
      );
    } else {
      // Jika result null, kemungkinan besar sedang OFFLINE
      _showErrorMessage(
        'Gagal generate QR Code. Pastikan koneksi internet stabil untuk pembayaran non-tunai.',
      );
    }
  }

  // BANK TRANSFER: Show bank details, kasir konfirmasi manual
  Future<void> _processBankTransferPayment() async {
    // 1. Simpan referensi data yang dibutuhkan di awal
    final method = _selectedPaymentMethod!;
    final posController = Provider.of<PosController>(context, listen: false);
    final freeItems = posController.getFreeItems();
    final orderType = posController.orderType;
    final tableNumber = posController.selectedTableNumber;
    final cartPromoDiscount = posController.cartLevelPromoDiscount ?? 0;

    // 2. Show bank details dialog
    final confirmed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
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
                  _currencyFormat.format(widget.totalAmount),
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

    if (confirmed != true) {
      if (!mounted) return;
      setState(() => _processingPayment = false);
      return;
    }

    // 3. Eksekusi Pembayaran
    final result = await transaksiServices.processBankTransferPayment(
      customerName: widget.customerName,
      customerId: widget.customerId,
      orderType: orderType,
      tableNumber: tableNumber,
      cartItems: widget.cartItems!,
      freeItems: freeItems,
      totalAmount: widget.totalAmount,
      paymentMethodId: method.id!,
      cartPromoDiscount: cartPromoDiscount,
    );

    if (!mounted) return;

    if (result['success']) {
      // Tampilkan pesan sesuai status koneksi
      _showSuccessMessage(
        result['offline'] == true
            ? 'Pembayaran transfer bank disimpan'
            : 'Pembayaran transfer bank berhasil dicatat!',
      );

      // Ambil data outlet sebelum navigasi
      final outlet = await services.getOutlet();

      // Cetak struk dapur
      await _printKitchenReceipt(result['data']['transaction'], outlet);

      await Future.delayed(const Duration(milliseconds: 500));

      posController.clearCustomer();

      if (!mounted) return;

      // 4. Navigasi Aman (Menghindari pop beruntun)
      final navigator = Navigator.of(context);
      navigator.pushAndRemoveUntil(
        MaterialPageRoute(
          builder:
              (_) => PaymentSuccessPage(
                transactionData: result['data'],
                cartItems: widget.cartItems!,
                outlet: outlet!,
              ),
        ),
        (route) => route.isFirst, // Bersihkan stack sampai ke Dashboard
      );
    } else {
      setState(() => _processingPayment = false);
      _showErrorMessage(result['message'] ?? 'Gagal memproses pembayaran');
    }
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

  String formatter(double value) {
    return value
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Pembayaran',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.cyan,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Container(
        color: Colors.grey[50],
        child: SafeArea(
          child: Column(
            children: [
              _buildTotalSection(),
              Expanded(
                child:
                    _loadingMethods
                        ? const Center(child: CircularProgressIndicator())
                        : _availablePaymentMethods.isEmpty
                        ? _buildEmptyState()
                        : SingleChildScrollView(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _buildPaymentMethodSection(),
                              const SizedBox(height: 20),

                              // Conditional sections
                              if (_selectedPaymentMethod?.type == 'cash')
                                _buildCashPaymentSection(),

                              if (_selectedPaymentMethod?.type == 'qris_static')
                                _buildQrisStaticInfo(),

                              if (_selectedPaymentMethod?.type ==
                                  'qris_dynamic')
                                _buildQrisDynamicInfo(),

                              if (_selectedPaymentMethod?.type ==
                                  'bank_transfer')
                                _buildBankTransferInfo(),

                              const SizedBox(height: 20),
                              _buildPaymentButton(),
                            ],
                          ),
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.payment, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'Tidak ada metode pembayaran aktif, periksa koneksi internet anda.',
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: _loadPaymentMethods,
            child: const Text('Muat Ulang'),
          ),
        ],
      ),
    );
  }

  Widget _buildTotalSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.cyan.shade600, Colors.cyan.shade500],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.cyan.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Total Pembayaran',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _currencyFormat.format(widget.totalAmount),
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.payment, color: Colors.cyan[700], size: 20),
            const SizedBox(width: 8),
            const Text(
              'Pilih Metode Pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AlignedGridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,

          itemCount: _availablePaymentMethods.length,
          itemBuilder: (context, index) {
            final method = _availablePaymentMethods[index];
            final isSelected = _selectedPaymentMethod?.id == method.id;

            final color = _getColorForType(method.type);
            final icon = _getIconForType(method.type);

            return InkWell(
              onTap: () {
                setState(() {
                  _selectedPaymentMethod = method;

                  // Reset cash fields jika bukan cash
                  if (method.type != 'cash') {
                    _cashController.clear();
                    _cashAmount = 0;
                    _changeAmount = 0;
                    _isPaymentValid = false;
                  }
                });
              },
              child: Container(
                height: 130,
                decoration: BoxDecoration(
                  color: isSelected ? color.withOpacity(0.1) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? color : Colors.grey.shade300,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow:
                      isSelected
                          ? [
                            BoxShadow(
                              color: color.withOpacity(0.2),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ]
                          : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isSelected ? color : Colors.grey.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        icon,
                        size: 28,
                        color: isSelected ? Colors.white : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      method.getTitle(),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isSelected ? color : Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      method.getSubtitle(),
                      style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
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
      case 'credit':
        return Colors.yellow.shade700;
      case 'open_nota':
        return Colors.orange.shade800;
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
      case 'credit':
        return Icons.credit_card;
      case 'open_nota':
        return Icons.note_alt;
      default:
        return Icons.payment;
    }
  }

  Future<void> _handleCreditPayment() async {
    final outlet = await MainServices().getOutlet();
    if (outlet == null) {
      _showErrorMessage('Data outlet tidak ditemukan');
      return;
    }

    // Check if credit feature enabled
    if (outlet.enableCustomerCredit == false) {
      _showErrorMessage('Fitur kredit tidak aktif untuk outlet ini');
      return;
    }

    // Show credit dialog
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder:
          (context) =>
              CreditDialog(totalAmount: widget.totalAmount, outlet: outlet),
    );

    if (result == null) {
      setState(() => _processingPayment = false); // Pastikan loading berhenti
      return; // user cancel
    }

    // Confirm
    final confirm = await confirmDialog(
      context,
      "Konfirmasi Kredit",
      "Apakah data sudah benar?\n\nCustomer: ${result['customer_name']}\nDP: ${_currencyFormat.format(result['dp_amount'])}\nSisa: ${_currencyFormat.format(widget.totalAmount - result['dp_amount'])}",
    );
    if (!confirm) return;

    setState(() => _processingPayment = true);

    try {
      final posController = Provider.of<PosController>(context, listen: false);
      // 🆕 Get free items from promotion result
      final freeItems = posController.getFreeItems();

      final response = await transaksiServices.createReceivableTransaction(
        orderType: posController.orderType,
        tableNumber: posController.selectedTableNumber,
        cartItems: widget.cartItems!,
        freeItems: freeItems,
        totalAmount: widget.totalAmount,
        customerName: result['customer_name'],
        customerContact: result['customer_contact'],
        dpAmount: result['dp_amount'] ?? 0,
        paymentMethodId: _selectedPaymentMethod!.id!,
        paymentMethod: _selectedPaymentMethod!.type,
        paymentMethodPayment: result['payment_method_payment'],
        bank: result['bank'],
        ewalletType: result['ewallet_type'],
        cartPromoDiscount: posController.cartLevelPromoDiscount ?? 0,
      );

      setState(() => _processingPayment = false);

      if (response['success']) {
        await Flushbar(
          margin: const EdgeInsets.all(16),
          borderRadius: BorderRadius.circular(12),
          backgroundColor: Color(0xFF10B981),
          icon: const Icon(Icons.check_circle, color: Colors.white),
          duration: const Duration(seconds: 2),
          messageText: const Text(
            'Piutang berhasil dibuat!',
            style: TextStyle(color: Colors.white),
          ),
        ).show(context);

        // // Clear cart & navigate
        // final posController = Provider.of<PosController>(
        //   context,
        //   listen: false,
        // );

        if (mounted) {
          List<CartItems> cartCopy = List<CartItems>.from(widget.cartItems!);

          // Navigate to PaymentSuccessPage dengan receivable data
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder:
                  (_) => PaymentSuccessPage(
                    transactionData: response['data'],
                    cartItems: cartCopy,
                    outlet: outlet,
                    receivableData: response['data'], // PASS receivable data!
                  ),
            ),
            (route) => route.isFirst,
          );
        }

        // posController.clearCart();
        // posController.resetAfterTransaction();
      } else {
        _showErrorMessage(response['message'] ?? 'Gagal membuat piutang');
      }
    } catch (e) {
      setState(() => _processingPayment = false);
      _showErrorMessage('Terjadi kesalahan: $e');
    }
  }

  Future<void> _handleOpenNota() async {
    if (widget.cartItems!.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cart masih kosong')));
      return;
    }

    final outlet = await MainServices().getOutlet();

    final posController = Provider.of<PosController>(context, listen: false);
    final freeItems = posController.getFreeItems();

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => CreateOpenNotaPage(
              paymentMethodId: _selectedPaymentMethod!.id!,
              paymentMethod: _selectedPaymentMethod!.type,
              cartItems: _convertToTransactionItems(outlet?.id ?? 1),
              freeItems: freeItems,
            ),
      ),
    );

    // Jika berhasil, clear cart
    if (result == true) {
      setState(() {
        widget.cartItems!.clear();
      });

      if (!mounted) return;
      Navigator.of(context).pop(true);

      // ScaffoldMessenger.of(context).showSnackBar(
      //   SnackBar(
      //     content: Text('Open nota berhasil dibuat'),
      //     backgroundColor: Colors.green,
      //   ),
      // );
    } else {
      Navigator.of(context).pop();
    }
  }

  // Convert cart items
  List<CartItems> _convertToTransactionItems(int outletId) {
    return widget.cartItems!.map((item) {
      bool isAppliedTier = item.appliedTier != null;
      bool isAppliedPromotion = item.appliedPromotion != null;
      double totalHarga = item.getBasePrice() * item.quantity;

      if (isAppliedTier) {
        totalHarga -=
            (item.getBasePrice() - (item.appliedTier?.price ?? 0)) *
            item.quantity;
      }

      if (isAppliedPromotion) {
        totalHarga -= item.promoDiscountAmount ?? 0;
      }

      return CartItems(
        isManual: item.isManual,
        outletId: outletId,
        product: item.product,
        variant: item.variant,
        quantity: item.quantity,
        totalHarga: totalHarga,

        // totalBayar:
        //     (item.getBasePrice() * item.quantity) -
        //     ((item.promoDiscountAmount ?? 0) +
        //         (item.getBasePrice() - (item.appliedTier?.price ?? 0))),
        subtotal: item.subtotal ?? 0,
        isPlusMinusInvisible: true,
        promoDiscountAmount: item.promoDiscountAmount,
        appliedTier: item.appliedTier,
      );
    }).toList();
  }

  // CASH PAYMENT SECTION
  Widget _buildCashPaymentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Masukkan Jumlah Uang',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _cashController,
          keyboardType: TextInputType.number,
          inputFormatters: [
            CurrencyInputFormatter(
              thousandSeparator: ThousandSeparator.Period,
              mantissaLength: 0,
              trailingSymbol: '',
            ),
          ],
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.payments_outlined, color: Colors.cyan[700]),
            prefixText: 'Rp ',
            prefixStyle: TextStyle(color: Colors.cyan[700], fontSize: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.cyan.shade700, width: 2),
            ),
            hintText: 'Jumlah uang tunai',
            filled: true,
            fillColor: Colors.white,
          ),
          style: const TextStyle(fontSize: 18),
        ),
        const SizedBox(height: 16),
        const Text(
          'Nominal Cepat',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildQuickAmountChip('Uang Pas', widget.totalAmount, true),
              _buildQuickAmountChip('20K', 20000, false),
              _buildQuickAmountChip('50K', 50000, false),
              _buildQuickAmountChip('100K', 100000, false),
              _buildQuickAmountChip(
                '+5K',
                bulatkanKeAtas(widget.totalAmount, 5000),
                false,
              ),
              _buildQuickAmountChip(
                '+50K',
                bulatkanKeAtas(widget.totalAmount, 50000),
                false,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildPaymentSummary(),
      ],
    );
  }

  Widget _buildQuickAmountChip(String label, double amount, bool isPrimary) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        label: Text(label),
        onPressed: () => _setPaymentAmount(amount),
        backgroundColor: isPrimary ? Colors.cyan[600] : Colors.cyan[50],
        labelStyle: TextStyle(
          color: isPrimary ? Colors.white : Colors.cyan[800],
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide(
          color: isPrimary ? Colors.cyan[600]! : Colors.cyan[300]!,
        ),
      ),
    );
  }

  Widget _buildPaymentSummary() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildSummaryRow(
              'Total Belanja',
              _currencyFormat.format(widget.totalAmount),
              Colors.black87,
            ),
            const Divider(height: 24),
            _buildSummaryRow(
              'Uang Diterima',
              _cashAmount > 0 ? _currencyFormat.format(_cashAmount) : '-',
              Colors.black87,
            ),
            const SizedBox(height: 12),
            _buildSummaryRow(
              'Kembalian',
              _cashAmount > 0 ? _currencyFormat.format(_changeAmount) : '-',
              _changeAmount >= 0 ? Colors.green[700]! : Colors.red[700]!,
              fontWeight: FontWeight.bold,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    Color valueColor, {
    FontWeight fontWeight = FontWeight.normal,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 14)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            color: valueColor,
            fontWeight: fontWeight,
          ),
        ),
      ],
    );
  }

  Widget _buildQrisStaticInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.qr_code_2, size: 64, color: Colors.purple[700]),
          const SizedBox(height: 12),
          Text(
            'QRIS',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.purple[900],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'QR Code akan ditampilkan untuk customer scan',
            style: TextStyle(fontSize: 13, color: Colors.purple[700]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.purple[700]),
                const SizedBox(width: 6),
                Text(
                  'Konfirmasi manual oleh kasir',
                  style: TextStyle(fontSize: 12, color: Colors.purple[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQrisDynamicInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.purple.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.qr_code_scanner, size: 64, color: Colors.purple[700]),
          const SizedBox(height: 12),
          Text(
            'QRIS Dynamic (Midtrans)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.purple[900],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'QR Code akan digenerate otomatis',
            style: TextStyle(fontSize: 13, color: Colors.purple[700]),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.purple[700]),
                const SizedBox(width: 6),
                Text(
                  'Verifikasi otomatis oleh sistem',
                  style: TextStyle(fontSize: 12, color: Colors.purple[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBankTransferInfo() {
    final method = _selectedPaymentMethod!;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance, size: 32, color: Colors.blue[700]),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.bankName ?? method.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[900],
                      ),
                    ),
                    Text(
                      'Transfer Bank',
                      style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          _buildInfoRow('Nomor Rekening', method.accountNumber ?? '-'),
          _buildInfoRow('Atas Nama', method.accountName ?? '-'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.info_outline, size: 16, color: Colors.blue[700]),
                const SizedBox(width: 6),
                Text(
                  'Konfirmasi manual setelah customer transfer',
                  style: TextStyle(fontSize: 12, color: Colors.blue[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 13, color: Colors.grey[700])),
          Text(
            value,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentButton() {
    bool isValid =
        _selectedPaymentMethod != null &&
        (_selectedPaymentMethod!.type != 'cash' || _isPaymentValid);

    return Column(
      children: [
        SizedBox(
          height: 54,
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isValid ? Colors.cyan[700] : Colors.grey.shade400,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: isValid ? 4 : 0,
            ),
            onPressed: isValid && !_processingPayment ? _completePayment : null,
            child:
                _processingPayment
                    ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                    : const Text(
                      'Proses Pembayaran',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
          ),
        ),
        if (!isValid &&
            _selectedPaymentMethod?.type == 'cash' &&
            _cashAmount > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Jumlah uang kurang dari total belanja',
              style: TextStyle(color: Colors.red[700], fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
      ],
    );
  }

  Future<bool> _printKitchenReceipt(
    Map<String, dynamic> transaction,
    Outlet? outlet,
  ) async {
    try {
      final bool isConnected = await PrintBluetoothThermal.connectionStatus;

      if (!isConnected) {
        print('Printer not connected for kitchen receipt');
        return false;
      }

      List<int> bytes = await _generateKitchenReceiptBytes(transaction);

      // final outlet = await services.getOutlet();

      dynamic result = false;
      if (outlet?.printKitchenReceipt == true) {
        int totalCopies = outlet?.kitchenReceiptCopies ?? 0;

        if (totalCopies == 0) result = true;

        for (var i = 0; i < totalCopies; i++) {
          // Jalankan perintah cetak
          result = await PrintBluetoothThermal.writeBytes(bytes);

          // Logika Feedback (Opsional)
          print(
            "Mencetak lembar ke-${i + 1} dari $totalCopies. Status: $result",
          );

          // Jangan beri delay pada cetakan TERAKHIR agar fungsi cepat selesai
          if (i < totalCopies - 1) {
            await Future.delayed(const Duration(seconds: 2));
          }
        }
      } else {
        // Jika memang tidak perlu cetak kitchen, kita set result true agar tidak dianggap error
        result = true;
      }

      if (result) {
        print('Kitchen receipt printed successfully');
        return true;
      } else {
        print('Failed to print kitchen receipt');
        return false;
      }
    } catch (e) {
      print('Error printing kitchen receipt: ${e.toString()}');
      return false;
    }
  }

  Future<List<int>> _generateKitchenReceiptBytes(
    Map<String, dynamic> transaction,
  ) async {
    final posController = Provider.of<PosController>(context, listen: false);
    final now = DateTime.now();

    final widthStr = await storage.read(key: 'printer_width');
    final printerWidth = int.tryParse(widthStr ?? '') ?? 58;

    final profile = await CapabilityProfile.load();
    final config = ReceiptLayoutConfig.fromPrinter(printerWidth);

    final generator = Generator(
      config.printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
      profile,
    );

    List<int> bytes = [];

    bytes += generator.reset();

    // ================= HEADER =================
    bytes += generator.text('** KITCHEN ORDER **', styles: config.header);

    bytes += generator.text('');

    // Order Type
    final orderTypeText =
        posController.orderType.value == 'dine_in'
            ? 'DINE IN'
            : posController.orderType.value == 'take_away'
            ? 'TAKE AWAY'
            : 'NONE';

    bytes += generator.text(
      orderTypeText,
      styles: config.centerNormal.copyWith(bold: true),
    );

    bytes += generator.text('');

    // Queue Number

    bytes += generator.text(
      'Queue No : ${transaction['queue_number'] ?? "-"}',
      styles: config.centerNormal.copyWith(bold: true),
    );

    bytes += generator.text('');

    // Order Ticket
    final orderTicket =
        posController.orderType.value == 'dine_in'
            ? 'D-${transaction['queue_number'] ?? "-"}'
            : posController.orderType.value == 'take_away'
            ? 'T-${transaction['queue_number'] ?? "-"}'
            : 'NONE';

    bytes += generator.text('Order Ticket : $orderTicket', styles: config.bold);

    // Time
    bytes += generator.text(
      'Time : ${DateFormat('dd/MM/yyyy HH:mm').format(now)}',
      styles: config.normal,
    );

    bytes += generator.text(config.divider());
    bytes += generator.emptyLines(1);

    // ================= ITEMS =================
    for (var item in widget.cartItems!) {
      final qtyText = item.quantity.toStringAsFixed(
        item.quantity.truncateToDouble() == item.quantity ? 0 : 2,
      );

      bytes += generator.text(
        '$qtyText x ${item.getDisplayName()}',
        styles: config.bold,
      );

      // Notes (jika mau dipakai lagi)
      // if (item.notes != null && item.notes!.isNotEmpty) {
      //   bytes += generator.text(
      //     'Note: ${item.notes}',
      //     styles: config.normal,
      //   );
      // }

      bytes += generator.text(config.divider());
    }

    // ================= FREE ITEMS =================
    final freeItems = posController.getFreeItems();
    if (freeItems.isNotEmpty) {
      bytes += generator.emptyLines(1);

      bytes += generator.text(
        '** FREE ITEMS **',
        styles: config.centerNormal.copyWith(bold: true),
      );

      bytes += generator.text(config.divider());

      for (var item in freeItems) {
        bytes += generator.text(
          '${item.quantity} x ${item.displayName} (FREE)',
          styles: config.bold,
        );
      }
    }

    // ================= FOOTER =================
    bytes += generator.emptyLines(1);
    bytes += generator.cut();

    return bytes;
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
}
