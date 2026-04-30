import 'dart:convert';
import 'dart:io';
import 'package:another_flushbar/flushbar.dart';
import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/services/services.dart';
import 'package:pos/utils/flushbar.dart';
import 'package:pos/utils/formatter.dart';
import 'package:pos/utils/print/escpos_formatter.dart';
import 'package:pos/utils/print/receipt_layout_config.dart';
import 'package:pos/utils/secure_storage.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';

class PengaturanPrinter extends StatefulWidget {
  const PengaturanPrinter({Key? key}) : super(key: key);

  @override
  State<PengaturanPrinter> createState() => _PengaturanPrinterState();
}

class _PengaturanPrinterState extends State<PengaturanPrinter> {
  final _formKey = GlobalKey<FormState>();
  final OutletService _outletService = OutletService();
  final TextEditingController _kitchenCopiesController =
      TextEditingController();

  bool _isLoading = false;
  bool _hasChanges = false;
  bool connected = false;
  String selectedDeviceName = "";
  List<BluetoothInfo> devices = [];

  int printerWidth = 58;

  // Fitur baru untuk kitchen print
  bool _printKitchenReceipt = false;
  int _kitchenReceiptCopies = 1;

  Outlet? _currentOutlet;
  bool _isInitializing = true;

  @override
  void initState() {
    super.initState();
    _initializeData();
    _checkBluetoothStatus();
    _loadPrinterWidth();
  }

  Future<void> _initializeData() async {
    try {
      // Load outlet dari storage
      _currentOutlet = await MainServices().getOutlet();

      print('ahga : ${_currentOutlet!.printKitchenReceipt}');
      if (_currentOutlet != null) {
        _printKitchenReceipt = _currentOutlet!.printKitchenReceipt;
        _kitchenReceiptCopies = _currentOutlet!.kitchenReceiptCopies;

        _kitchenCopiesController.text = _kitchenReceiptCopies.toString();
      }

      _kitchenCopiesController.addListener(_onFieldChanged);

      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    } catch (e) {
      print('Error initializing data: $e');
      if (mounted) {
        setState(() {
          _isInitializing = false;
        });
      }
    }
  }

  void _onFieldChanged() {
    if (!_hasChanges) {
      setState(() {
        _hasChanges = true;
      });
    }
  }

  @override
  void dispose() {
    _kitchenCopiesController.dispose();
    super.dispose();
  }

  Future<void> _checkBluetoothStatus() async {
    if (!mounted) return;
    final bool isEnabled = await PrintBluetoothThermal.bluetoothEnabled;
    final bool isConnected = await PrintBluetoothThermal.connectionStatus;
    setState(() => connected = isEnabled && isConnected);
  }

  Future<void> _loadPrinterWidth() async {
    final width = await MainServices().getPrinterWidth();
    if (!mounted) return;
    setState(() => printerWidth = width);
  }

  Future<void> _scanDevices() async {
    setState(() => devices = []);

    try {
      // 1. Cek & Request Izin (Terutama untuk Android 12+ / API 31+)
      if (Platform.isAndroid) {
        Map<Permission, PermissionStatus> statuses =
            await [
              Permission.bluetoothScan,
              Permission.bluetoothConnect,
              Permission.location, // Wajib untuk scan perangkat baru
            ].request();

        if (statuses.values.any((status) => status.isDenied)) {
          _showSnackBar(
            "Izin Bluetooth/Lokasi ditolak. Aplikasi tidak bisa mencari printer.",
          );
          return;
        }
      }

      // 2. Cek apakah Bluetooth aktif
      final bool isBluetoothOn = await PrintBluetoothThermal.bluetoothEnabled;
      if (!isBluetoothOn) {
        _showSnackBar("Bluetooth mati. Mohon nyalakan Bluetooth Anda.");
        return;
      }

      _showSnackBar("Sedang mencari perangkat...", isLoading: true);

      // 3. Mencari perangkat BARU (Scanning)
      // Gunakan fungsi ini untuk mencari yang belum paired
      final List<BluetoothInfo> result =
          await PrintBluetoothThermal.pairedBluetooths;

      /* Catatan: Beberapa versi library ini menggunakan 
       PrintBluetoothThermal.scan() untuk perangkat baru. 
       Jika tidak ada, user tetap disarankan pairing manual sekali 
       di pengaturan HP agar stabil.
    */

      if (result.isEmpty) {
        _showSnackBar(
          "Tidak ada printer ditemukan. Pastikan printer dalam mode pairing.",
        );
      } else {
        _showSnackBar("Ditemukan ${result.length} perangkat.");
      }

      setState(() => devices = result);
    } catch (e) {
      _showSnackBar("Terjadi kesalahan: $e");
    }
  }

  // Fungsi Helper untuk menampilkan pesan
  void _showSnackBar(String message, {bool isLoading = false}) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (isLoading)
              Padding(
                padding: EdgeInsetsGeometry.symmetric(
                  horizontal: 15,
                  vertical: 2,
                ),
                child: const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                ),
              ),
            Expanded(child: Text(message)),
          ],
        ),
        duration: Duration(seconds: isLoading ? 2 : 3),
      ),
    );
  }

  Future<void> _connectToDevice(String mac, String name) async {
    setState(() {
      connected = false;
      selectedDeviceName = name;
    });

    final bool result = await PrintBluetoothThermal.connect(
      macPrinterAddress: mac,
    );
    if (result) {
      setState(() => connected = true);
      // _showConnectionFlushbar('Berhasil terhubung ke $name', isSuccess: true);
      flushbarV2(
        context,
        'Berhasil terhubung ke $name',
        Colors.green.shade600,
        Icons.check_circle,
      );
    }

    _checkBluetoothStatus();
  }

  Future<void> _disconnectPrinter() async {
    final bool status = await PrintBluetoothThermal.disconnect;
    setState(() => connected = false);
    if (status) {
      _showConnectionFlushbar('Printer berhasil diputus', isSuccess: true);
    }
  }

  void _showConnectionFlushbar(String message, {bool isSuccess = true}) {
    Flushbar(
      margin: const EdgeInsets.all(16),
      borderRadius: BorderRadius.circular(12),
      backgroundColor: isSuccess ? Color(0xFF10B981) : Colors.red,
      icon: Icon(
        isSuccess ? Icons.check_circle : Icons.error_outline,
        color: Colors.white,
      ),
      duration: const Duration(seconds: 3),
      messageText: Text(message, style: const TextStyle(color: Colors.white)),
    ).show(context);
  }

  Future<void> _saveSettings() async {
    if (_currentOutlet == null) {
      _showErrorSnackBar('Data outlet tidak ditemukan');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      _currentOutlet!.printKitchenReceipt = _printKitchenReceipt;
      _currentOutlet!.kitchenReceiptCopies = int.parse(
        _kitchenCopiesController.text,
      );

      final success = await _outletService.updateOutlet(_currentOutlet!);

      if (mounted) {
        if (success) {
          await saveOutletToStorage(_currentOutlet!);
          await savePrinterWidth(printerWidth);
          _showSuccessDialog();
          setState(() {
            _hasChanges = false;
          });
        } else {
          throw Exception('Gagal menyimpan pengaturan');
        }
      }
    } catch (e) {
      if (mounted) {
        _showErrorSnackBar('Gagal menyimpan: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> saveOutletToStorage(Outlet outlet) async {
    await storage.write(key: '_outlet', value: jsonEncode(outlet.toJson()));
  }

  Future<void> savePrinterWidth(int width) async {
    if (width != 58 && width != 80) {
      throw Exception('Invalid printer width');
    }
    await storage.write(key: StorageKeys.printerWidth, value: width.toString());
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.check_circle,
                    size: 60,
                    color: Colors.green,
                  ),
                ),
                SizedBox(height: 24),
                Text(
                  'Berhasil!',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 12),
                Text(
                  'Pengaturan printer berhasil disimpan',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    if (_currentOutlet != null) {
                      Navigator.pop(context, _currentOutlet);
                    } else {
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.cyan,
                    padding: EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'OK',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    if (!_hasChanges) return true;

    final result = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.orange,
                  size: 28,
                ),
                SizedBox(width: 12),
                Text(
                  'Perubahan Belum Disimpan',
                  style: TextStyle(fontSize: 18),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            content: Text(
              'Anda memiliki perubahan yang belum disimpan. Apakah Anda yakin ingin keluar?',
              style: TextStyle(color: Colors.grey[700]),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  'Batal',
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Keluar',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );

    return result ?? false;
  }

  Future<void> _printTestReceipt() async {
    if (!connected) {
      _showConnectionFlushbar('Printer belum terhubung', isSuccess: false);
      return;
    }

    try {
      final widthStr = await storage.read(key: 'printer_width');
      final printerWidth = int.tryParse(widthStr ?? '') ?? 58;

      final layout = ReceiptLayoutConfig.fromPrinter(printerWidth);
      final profile = await CapabilityProfile.load();
      final generator = Generator(
        printerWidth == 80 ? PaperSize.mm80 : PaperSize.mm58,
        profile,
      );

      final f = EscPosFormatter(layout);
      List<int> bytes = [];

      bytes += generator.text('POS TEST RECEIPT', styles: layout.header);
      bytes += generator.text('Outlet Demo', styles: layout.bold);
      bytes += generator.text('Jl. Contoh No. 123', styles: layout.normal);
      bytes += generator.text('Tel: 08123456789', styles: layout.normal);
      bytes += generator.text(layout.divider());

      bytes += generator.text(
        'Date: ${DateTime.now().toString().substring(0, 16)}',
      );
      bytes += generator.text('Order: TEST-001');
      bytes += generator.text(layout.divider());

      bytes += generator.text(
        f.header('Item', 'Subtotal'),
        styles: layout.bold,
      );
      bytes += generator.text(layout.divider());

      final items = [
        {'name': 'Nasi Goreng Spesial', 'qty': 2, 'price': 15000},
        {'name': 'Es Teh Manis', 'qty': 1, 'price': 5000},
        {'name': 'Ayam Geprek Sambal Matah', 'qty': 1, 'price': 18000},
      ];

      for (final item in items) {
        for (final line in f.wrap(item['name'] as String)) {
          bytes += generator.text(line, styles: layout.bold);
        }

        final qtyPrice = '${item['qty']} x ${formatter(item['price'] as int)}';
        final subtotal = formatter(
          (item['qty'] as int) * (item['price'] as int),
        );

        bytes += generator.text(f.row(qtyPrice, subtotal));
      }

      bytes += generator.text(layout.divider());

      bytes += generator.text(
        f.row('TOTAL', formatter(53000)),
        styles: layout.total,
      );

      bytes += generator.text(layout.divider());

      bytes += generator.text(
        'TEST BERHASIL',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );

      bytes += generator.text(
        printerWidth == 80 ? 'Printer 80mm OK' : 'Printer 58mm OK',
        styles: const PosStyles(align: PosAlign.center),
      );

      bytes += generator.emptyLines(3);
      bytes += generator.cut();

      await PrintBluetoothThermal.writeBytes(bytes);

      _showConnectionFlushbar('Test print berhasil', isSuccess: true);
    } catch (e) {
      _showConnectionFlushbar('Test print gagal: $e', isSuccess: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Show loading saat data belum ready
    if (_isInitializing || _currentOutlet == null) {
      return Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.grey[800]),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            'Pengaturan Printer',
            style: TextStyle(
              color: Colors.grey[800],
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.cyan),
              ),
              SizedBox(height: 16),
              Text(
                'Memuat data...',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, color: Colors.grey[800]),
            onPressed: () async {
              if (await _onWillPop()) {
                Navigator.pop(context);
              }
            },
          ),
          title: Text(
            'Pengaturan Printer',
            style: TextStyle(
              color: Colors.grey[800],
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          actions: [
            if (_hasChanges)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade50,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.orange.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.edit, size: 14, color: Colors.orange),
                        SizedBox(width: 4),
                        Text(
                          'Belum disimpan',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // Header Section
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.cyan.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.print, size: 60, color: Colors.cyan),
                    ),
                    SizedBox(height: 16),
                    Text(
                      _currentOutlet?.outletName ?? 'Outlet',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Kelola koneksi printer dan pengaturan cetak',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Form Section
              Padding(
                padding: EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Koneksi Printer Section
                      _buildSectionTitle('Koneksi Printer', Icons.bluetooth),
                      SizedBox(height: 16),
                      _buildModernCard(
                        child: Column(
                          children: [
                            if (connected) ...[
                              _buildConnectedDeviceInfo(),
                              Divider(height: 1, color: Colors.grey[200]),
                              _buildTestPrintButton(),
                            ] else ...[
                              _buildScanButton(),
                              if (devices.isNotEmpty) ...[
                                Divider(height: 1, color: Colors.grey[200]),
                                _buildDeviceList(),
                              ],
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 32),

                      // Ukuran Kertas Section
                      _buildSectionTitle('Ukuran Kertas', Icons.straighten),
                      SizedBox(height: 16),
                      _buildModernCard(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Expanded(child: _buildPaperSizeOption(58)),
                              SizedBox(width: 12),
                              Expanded(child: _buildPaperSizeOption(80)),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 32),

                      // Struk Kitchen Section
                      _buildSectionTitle('Struk Kitchen', Icons.restaurant),
                      SizedBox(height: 8),
                      Text(
                        'Cetak struk khusus untuk dapur setelah pembayaran',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 16),
                      _buildModernCard(
                        child: Column(
                          children: [
                            _buildModernSwitchTile(
                              title: 'Aktifkan Print Struk Kitchen',
                              subtitle:
                                  'Cetak otomatis struk kitchen setelah pembayaran',
                              icon: Icons.print_outlined,
                              value: _printKitchenReceipt,
                              onChanged: (value) {
                                setState(() {
                                  _printKitchenReceipt = value;
                                  _hasChanges = true;
                                });
                              },
                            ),
                            if (_printKitchenReceipt) ...[
                              Divider(height: 1, color: Colors.grey[200]),
                              Padding(
                                padding: EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.cyan.withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.content_copy,
                                            size: 18,
                                            color: Colors.cyan,
                                          ),
                                        ),
                                        SizedBox(width: 12),
                                        Text(
                                          'Jumlah Salinan',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.grey[800],
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 12),
                                    TextFormField(
                                      controller: _kitchenCopiesController,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: [
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      decoration: InputDecoration(
                                        hintText: 'Masukkan jumlah (1-10)',
                                        hintStyle: TextStyle(
                                          color: Colors.grey[400],
                                          fontSize: 13,
                                        ),
                                        filled: true,
                                        fillColor: Colors.grey[50],
                                        prefixIcon: Icon(
                                          Icons.format_list_numbered,
                                          color: Colors.cyan,
                                          size: 20,
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey[300]!,
                                          ),
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.grey[300]!,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.cyan,
                                            width: 2,
                                          ),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 14,
                                        ),
                                      ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Jumlah salinan harus diisi';
                                        }
                                        final number = int.tryParse(value);
                                        if (number == null) {
                                          return 'Harus berupa angka';
                                        }
                                        if (number < 1 || number > 10) {
                                          return 'Jumlah harus antara 1-10';
                                        }
                                        return null;
                                      },
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Tentukan berapa kali struk kitchen akan dicetak',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      SizedBox(height: 32),

                      // Info Section
                      _buildInfoCard(),
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar:
            _hasChanges
                ? Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: SafeArea(
                    child: SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveSettings,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.cyan,
                          disabledBackgroundColor: Colors.grey[300],
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        child:
                            _isLoading
                                ? SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : Text(
                                  'Simpan Perubahan',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                  ),
                )
                : null,
      ),
    );
  }

  Widget _buildSectionTitle(String title, IconData icon) {
    return Row(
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
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  Widget _buildModernCard({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildModernSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: value ? Colors.cyan.withOpacity(0.1) : Colors.grey[100],
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 24,
              color: value ? Colors.cyan : Colors.grey[400],
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          SizedBox(width: 12),
          Switch(value: value, onChanged: onChanged, activeColor: Colors.cyan),
        ],
      ),
    );
  }

  Widget _buildConnectedDeviceInfo() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.bluetooth_connected,
              size: 28,
              color: Colors.green,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedDeviceName,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: Colors.green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Terhubung',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.green,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          OutlinedButton.icon(
            onPressed: _disconnectPrinter,
            icon: Icon(Icons.link_off, size: 16),
            label: Text('Putus'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: BorderSide(color: Colors.red),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTestPrintButton() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: _printTestReceipt,
          icon: Icon(Icons.receipt_long, size: 20),
          label: Text(
            'Test Print',
            style: TextStyle(fontWeight: FontWeight.w600),
          ),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.cyan,
            side: BorderSide(color: Colors.cyan, width: 1.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildScanButton() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _scanDevices,
          icon: Icon(Icons.bluetooth_searching, size: 20),
          label: Text(
            'Scan Perangkat Bluetooth',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.cyan,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.symmetric(vertical: 14),
            elevation: 0,
          ),
        ),
      ),
    );
  }

  Widget _buildDeviceList() {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Perangkat Ditemukan',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(height: 12),
          ...devices.map((device) => _buildDeviceItem(device)).toList(),
        ],
      ),
    );
  }

  Widget _buildDeviceItem(BluetoothInfo device) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          Icon(Icons.print, color: Colors.grey[600], size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  device.macAdress,
                  style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: () => _connectToDevice(device.macAdress, device.name),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.cyan,
              side: BorderSide(color: Colors.cyan),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: Text(
              'Hubungkan',
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaperSizeOption(int size) {
    final isSelected = printerWidth == size;
    return InkWell(
      onTap: () {
        setState(() {
          printerWidth = size;
          _hasChanges = true;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.cyan.withOpacity(0.1) : Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? Colors.cyan : Colors.grey[300]!,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.receipt,
              color: isSelected ? Colors.cyan : Colors.grey[400],
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              '$size mm',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.cyan : Colors.grey[700],
              ),
            ),
            if (isSelected) ...[
              SizedBox(height: 4),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.cyan,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Dipilih',
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.blue.shade700, size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Informasi',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue.shade700,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pastikan printer sudah dipasangkan (paired) dengan perangkat melalui pengaturan Bluetooth sebelum melakukan scan.',
                  style: TextStyle(fontSize: 12, color: Colors.blue.shade700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
