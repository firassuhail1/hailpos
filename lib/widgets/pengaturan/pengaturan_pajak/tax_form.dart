import 'package:flutter/material.dart';
import 'package:pos/services/outlet_tax_setting_services.dart';
import 'package:pos/services/services.dart';

class TaxFormPage extends StatefulWidget {
  final Map<String, dynamic>? existingData;
  TaxFormPage({this.existingData});

  @override
  _TaxFormPageState createState() => _TaxFormPageState();
}

class _TaxFormPageState extends State<TaxFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _service = TaxSettingsService();

  // Controllers
  late TextEditingController nameCtrl;
  late TextEditingController taxPercentCtrl;
  late TextEditingController servicePercentCtrl;
  late TextEditingController outletIdCtrl;

  String taxType = 'exclusive';
  bool isActive = true;
  bool _isLoading = false;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    // Inisialisasi data jika mode Edit
    nameCtrl = TextEditingController(
      text: widget.existingData?['tax_name'] ?? 'PPN',
    );
    taxPercentCtrl = TextEditingController(
      text: (widget.existingData?['tax_percentage'] ?? '0').toString(),
    );
    servicePercentCtrl = TextEditingController(
      text:
          (widget.existingData?['service_charge_percentage'] ?? '0').toString(),
    );
    outletIdCtrl = TextEditingController(
      text: (widget.existingData?['outlet_id'] ?? '').toString(),
    );
    taxType = widget.existingData?['tax_type'] ?? 'exclusive';
    isActive =
        widget.existingData?['is_active'] == 1 ||
        widget.existingData?['is_active'] == true;

    // Add listeners
    nameCtrl.addListener(_onFieldChanged);
    taxPercentCtrl.addListener(_onFieldChanged);
    servicePercentCtrl.addListener(_onFieldChanged);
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
    nameCtrl.dispose();
    taxPercentCtrl.dispose();
    servicePercentCtrl.dispose();
    outletIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final outlet = await MainServices().getOutlet();

      final data = {
        'outlet_id': int.tryParse(outletIdCtrl.text) ?? outlet?.id,
        'tax_name': nameCtrl.text,
        'tax_percentage': double.parse(taxPercentCtrl.text),
        'tax_type': taxType,
        'service_charge_percentage': double.parse(servicePercentCtrl.text),
        'is_active': isActive,
      };

      // print("jaja : $data");
      bool success = await _service.updateTaxSettings(data);

      if (mounted) {
        if (success) {
          _showSuccessDialog();
        } else {
          throw Exception('Gagal menyimpan pajak');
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
                  widget.existingData == null
                      ? 'Pajak berhasil ditambahkan'
                      : 'Pajak berhasil diperbarui',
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
                    Navigator.pop(context);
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
                Text('Perubahan Belum Disimpan'),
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
    final isEditMode = widget.existingData != null;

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
            isEditMode ? 'Edit Pajak' : 'Tambah Pajak',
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
                        isEditMode ? Icons.edit : Icons.add_circle_outline,
                        size: 60,
                        color: Colors.cyan,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      isEditMode
                          ? 'Edit Pengaturan Pajak'
                          : 'Tambah Pajak Baru',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      isEditMode
                          ? 'Perbarui informasi pajak outlet'
                          : 'Lengkapi informasi pajak untuk outlet',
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
                      // Informasi Dasar Section
                      _buildSectionTitle('Informasi Dasar', Icons.info_outline),
                      SizedBox(height: 16),
                      _buildModernCard(
                        child: Padding(
                          padding: EdgeInsets.all(20),
                          child: Column(
                            children: [
                              _buildModernTextField(
                                controller: nameCtrl,
                                label: 'Nama Pajak',
                                hint: 'Contoh: PPN, PPh, Service Charge',
                                icon: Icons.label_outline,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return 'Nama pajak tidak boleh kosong';
                                  }
                                  return null;
                                },
                              ),
                              SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildModernTextField(
                                      controller: taxPercentCtrl,
                                      label: 'Pajak (%)',
                                      hint: '0',
                                      icon: Icons.percent,
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Wajib diisi';
                                        }
                                        if (double.tryParse(value) == null) {
                                          return 'Format salah';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: _buildModernTextField(
                                      controller: servicePercentCtrl,
                                      label: 'Service Charge (%)',
                                      hint: '0',
                                      icon: Icons.room_service,
                                      keyboardType:
                                          TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      validator: (value) {
                                        if (value == null || value.isEmpty) {
                                          return 'Wajib diisi';
                                        }
                                        if (double.tryParse(value) == null) {
                                          return 'Format salah';
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 32),

                      // Pengaturan Pajak Section
                      _buildSectionTitle(
                        'Pengaturan Pajak',
                        Icons.settings_outlined,
                      ),
                      SizedBox(height: 16),
                      _buildModernCard(
                        child: Column(
                          children: [
                            Padding(
                              padding: EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Tipe Pajak',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.grey[800],
                                    ),
                                  ),
                                  SizedBox(height: 12),
                                  _buildTaxTypeSelector(),
                                ],
                              ),
                            ),
                            Divider(height: 1, color: Colors.grey[200]),
                            _buildModernSwitchTile(
                              title: 'Status Aktif',
                              subtitle: 'Aktifkan pajak untuk outlet ini',
                              icon: Icons.toggle_on_outlined,
                              value: isActive,
                              onChanged: (value) {
                                setState(() {
                                  isActive = value;
                                  _hasChanges = true;
                                });
                              },
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 32),

                      // Preview Section
                      _buildSectionTitle('Preview Perhitungan', Icons.preview),
                      SizedBox(height: 16),
                      _buildTaxPreview(),
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Container(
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
                onPressed: _isLoading ? null : _save,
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
        ),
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

  Widget _buildModernTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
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
          keyboardType: keyboardType,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 13),
            filled: true,
            fillColor: Colors.white,
            prefixIcon: Icon(icon, color: Colors.cyan, size: 20),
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
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red, width: 1),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.red, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildTaxTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: _buildTaxTypeOption(
            value: 'exclusive',
            label: 'Exclusive',
            description: 'Pajak ditambahkan ke harga',
            icon: Icons.add_circle_outline,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildTaxTypeOption(
            value: 'inclusive',
            label: 'Inclusive',
            description: 'Pajak sudah termasuk',
            icon: Icons.check_circle_outline,
          ),
        ),
      ],
    );
  }

  Widget _buildTaxTypeOption({
    required String value,
    required String label,
    required String description,
    required IconData icon,
  }) {
    final isSelected = taxType == value;

    return InkWell(
      onTap: () {
        setState(() {
          taxType = value;
          _hasChanges = true;
        });
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: EdgeInsets.all(16),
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
              icon,
              color: isSelected ? Colors.cyan : Colors.grey[400],
              size: 32,
            ),
            SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.cyan : Colors.grey[700],
              ),
            ),
            SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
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

  Widget _buildTaxPreview() {
    final taxPercent = double.tryParse(taxPercentCtrl.text) ?? 0;
    final servicePercent = double.tryParse(servicePercentCtrl.text) ?? 0;
    final basePrice = 100000.0;

    double taxAmount = 0;
    double serviceAmount = 0;
    double total = 0;

    if (taxType == 'exclusive') {
      taxAmount = basePrice * taxPercent / 100;
      serviceAmount = basePrice * servicePercent / 100;
      total = basePrice + taxAmount + serviceAmount;
    } else {
      // Inclusive
      total = basePrice;
      taxAmount = basePrice * taxPercent / (100 + taxPercent + servicePercent);
      serviceAmount =
          basePrice * servicePercent / (100 + taxPercent + servicePercent);
    }

    return _buildModernCard(
      child: Container(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Row(
              children: [
                Icon(Icons.visibility, size: 16, color: Colors.cyan),
                SizedBox(width: 8),
                Text(
                  'Simulasi Perhitungan',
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
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[200]!, width: 1.5),
              ),
              child: Column(
                children: [
                  _buildPreviewRow(
                    'Harga Dasar',
                    'Rp ${basePrice.toStringAsFixed(0)}',
                  ),
                  if (taxType == 'exclusive') ...[
                    SizedBox(height: 12),
                    _buildPreviewRow(
                      'Pajak ($taxPercent%)',
                      'Rp ${taxAmount.toStringAsFixed(0)}',
                      isHighlight: true,
                    ),
                    SizedBox(height: 12),
                    _buildPreviewRow(
                      'Service ($servicePercent%)',
                      'Rp ${serviceAmount.toStringAsFixed(0)}',
                      isHighlight: true,
                    ),
                  ],
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: Divider(height: 1, color: Colors.grey[300]),
                  ),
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
                          'Rp ${total.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: Colors.cyan[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (taxType == 'inclusive') ...[
                    SizedBox(height: 12),
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Rincian (Sudah termasuk):',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.blue[700],
                            ),
                          ),
                          SizedBox(height: 6),
                          _buildPreviewRow(
                            '• Pajak ($taxPercent%)',
                            'Rp ${taxAmount.toStringAsFixed(0)}',
                            isSmall: true,
                          ),
                          SizedBox(height: 4),
                          _buildPreviewRow(
                            '• Service ($servicePercent%)',
                            'Rp ${serviceAmount.toStringAsFixed(0)}',
                            isSmall: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewRow(
    String label,
    String value, {
    bool isHighlight = false,
    bool isSmall = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isSmall ? 11 : 12,
            color: isHighlight ? Colors.cyan[700] : Colors.grey[700],
            fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isSmall ? 11 : 12,
            color: isHighlight ? Colors.cyan[700] : Colors.grey[700],
            fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
