import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/utils/secure_storage.dart';

class PengaturanStruk extends StatefulWidget {
  final Outlet outlet;

  const PengaturanStruk({Key? key, required this.outlet}) : super(key: key);

  @override
  State<PengaturanStruk> createState() => _PengaturanStrukState();
}

class _PengaturanStrukState extends State<PengaturanStruk> {
  final _formKey = GlobalKey<FormState>();
  final OutletService _outletService = OutletService();

  bool _isLoading = false;
  bool _hasChanges = false;

  late TextEditingController _note1Controller;
  late TextEditingController _note2Controller;
  late TextEditingController _note3Controller;

  late bool _showQueueOnReceipt;
  late bool _pembulatanHarga;
  late bool _deringScan;

  late Outlet _currentOutlet;

  @override
  void initState() {
    super.initState();
    _currentOutlet = widget.outlet;
    print(_currentOutlet.showQueueOnReceipt);
    print(_currentOutlet.image);
    _initializeData();
  }

  void _initializeData() {
    _note1Controller = TextEditingController(text: _currentOutlet.note1 ?? '');
    _note2Controller = TextEditingController(text: _currentOutlet.note2 ?? '');
    _note3Controller = TextEditingController(text: _currentOutlet.note3 ?? '');

    _showQueueOnReceipt = _currentOutlet.showQueueOnReceipt;
    _pembulatanHarga = _currentOutlet.pembulatanHarga ?? true;
    _deringScan = _currentOutlet.deringScan ?? true;

    _note1Controller.addListener(_onFieldChanged);
    _note2Controller.addListener(_onFieldChanged);
    _note3Controller.addListener(_onFieldChanged);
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
    _note1Controller.dispose();
    _note2Controller.dispose();
    _note3Controller.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      _currentOutlet.note1 = _note1Controller.text;
      _currentOutlet.note2 = _note2Controller.text;
      _currentOutlet.note3 = _note3Controller.text;
      _currentOutlet.showQueueOnReceipt = _showQueueOnReceipt;
      _currentOutlet.pembulatanHarga = _pembulatanHarga;
      _currentOutlet.deringScan = _deringScan;

      print("show queue : ${_currentOutlet.showQueueOnReceipt}");

      final success = await _outletService.updateOutlet(_currentOutlet);

      if (mounted) {
        if (success) {
          await saveOutletToStorage(_currentOutlet);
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
                  'Pengaturan struk berhasil disimpan',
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
                    Navigator.pop(context, _currentOutlet);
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
                  style: TextStyle(fontSize: 20),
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

  @override
  Widget build(BuildContext context) {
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
            'Pengaturan Struk',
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
                      child: Icon(
                        Icons.receipt_long,
                        size: 60,
                        color: Colors.cyan,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      _currentOutlet.outletName,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Atur tampilan dan konten struk untuk outlet ini',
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
                      // Pengaturan Tampilan Section
                      _buildSectionTitle(
                        'Pengaturan Tampilan',
                        Icons.visibility,
                      ),
                      SizedBox(height: 16),
                      _buildModernCard(
                        child: Column(
                          children: [
                            _buildModernSwitchTile(
                              title: 'Tampilkan Nomor Antrian',
                              subtitle:
                                  'Nomor antrian akan muncul di struk pelanggan',
                              icon: Icons.confirmation_number_outlined,
                              value: _showQueueOnReceipt,
                              onChanged: (value) {
                                setState(() {
                                  _showQueueOnReceipt = value;
                                  _hasChanges = true;
                                });
                              },
                            ),
                            Divider(height: 1, color: Colors.grey[200]),
                            _buildModernSwitchTile(
                              title: 'Pembulatan Harga',
                              subtitle:
                                  'Bulatkan total harga ke angka bulat terdekat',
                              icon: Icons.calculate_outlined,
                              value: _pembulatanHarga,
                              onChanged: (value) {
                                setState(() {
                                  _pembulatanHarga = value;
                                  _hasChanges = true;
                                });
                              },
                            ),
                            Divider(height: 1, color: Colors.grey[200]),
                            _buildModernSwitchTile(
                              title: 'Dering Saat Scan',
                              subtitle: 'Mainkan suara saat barcode di-scan',
                              icon: Icons.volume_up_outlined,
                              value: _deringScan,
                              onChanged: (value) {
                                setState(() {
                                  _deringScan = value;
                                  _hasChanges = true;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 32),

                      // Catatan Footer Section
                      _buildSectionTitle(
                        'Catatan Footer Struk',
                        Icons.note_outlined,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Catatan akan ditampilkan di bagian bawah struk',
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                      ),
                      SizedBox(height: 16),
                      _buildModernTextField(
                        controller: _note1Controller,
                        label: 'Catatan 1',
                        hint: 'Contoh: Terima kasih atas kunjungan Anda',
                        maxLength: 100,
                        icon: Icons.notes,
                      ),
                      SizedBox(height: 16),
                      _buildModernTextField(
                        controller: _note2Controller,
                        label: 'Catatan 2',
                        hint:
                            'Contoh: Barang yang sudah dibeli tidak dapat ditukar',
                        maxLength: 100,
                        icon: Icons.notes,
                      ),
                      SizedBox(height: 16),
                      _buildModernTextField(
                        controller: _note3Controller,
                        label: 'Catatan 3',
                        hint:
                            'Contoh: Simpan struk ini sebagai bukti pembayaran',
                        maxLength: 100,
                        icon: Icons.notes,
                      ),
                      SizedBox(height: 32),

                      // Preview Section
                      _buildSectionTitle('Preview Struk', Icons.preview),
                      SizedBox(height: 16),
                      _buildReceiptPreview(),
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

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    int? maxLength,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          maxLength: maxLength,
          maxLines: 2,
          minLines: 1,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(icon, color: Colors.cyan, size: 20),
            counterStyle: TextStyle(fontSize: 11),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.cyan, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildReceiptPreview() {
    return _buildModernCard(
      child: Container(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            // Preview Label
            Row(
              children: [
                Icon(Icons.visibility, size: 16, color: Colors.cyan),
                SizedBox(width: 8),
                Text(
                  'Preview',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.cyan,
                    letterSpacing: 0.5,
                  ),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    'Contoh',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Receipt Content
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!, width: 1.5),
              ),
              child: Column(
                children: [
                  // Header
                  Text(
                    _currentOutlet.outletName,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (_currentOutlet.streetAddress != null &&
                      _currentOutlet.streetAddress!.isNotEmpty) ...[
                    SizedBox(height: 6),
                    Text(
                      _currentOutlet.streetAddress!,
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  if (_currentOutlet.noHp != null &&
                      _currentOutlet.noHp!.isNotEmpty) ...[
                    SizedBox(height: 4),
                    Text(
                      'Telp: ${_currentOutlet.noHp}',
                      style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  ],
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: Colors.grey[300]),
                  ),

                  // Queue Number
                  if (_showQueueOnReceipt) ...[
                    Container(
                      padding: EdgeInsets.symmetric(
                        vertical: 10,
                        horizontal: 16,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.blue[200]!,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.confirmation_number,
                            size: 18,
                            color: Colors.blue[700],
                          ),
                          SizedBox(width: 8),
                          Text(
                            'No. Antrian: A001',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                  ],

                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 8),
                    child: Divider(height: 1, color: Colors.grey[300]),
                  ),

                  // Sample Items
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Produk Sample x1',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                      Text(
                        'Rp 10.350',
                        style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                  SizedBox(height: 8),
                  Divider(height: 1, color: Colors.grey[300]),
                  SizedBox(height: 12),

                  // Total
                  Container(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.cyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'TOTAL',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.cyan[700],
                          ),
                        ),
                        Text(
                          _pembulatanHarga ? 'Rp 10.000' : 'Rp 10.350',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.cyan[700],
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Footer Notes
                  if (_note1Controller.text.isNotEmpty ||
                      _note2Controller.text.isNotEmpty ||
                      _note3Controller.text.isNotEmpty) ...[
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: Colors.grey[300]),
                    ),
                    if (_note1Controller.text.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          _note1Controller.text,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[700],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (_note2Controller.text.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(bottom: 6),
                        child: Text(
                          _note2Controller.text,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[700],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    if (_note3Controller.text.isNotEmpty)
                      Text(
                        _note3Controller.text,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                        textAlign: TextAlign.center,
                      ),
                  ],

                  SizedBox(height: 12),
                  Divider(height: 1, color: Colors.grey[300]),
                  SizedBox(height: 8),
                  Text(
                    'Tanggal: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}',
                    style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
