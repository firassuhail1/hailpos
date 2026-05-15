import 'package:flutter/material.dart';
import 'package:pos/models/TransactionSetting.dart';
import 'package:pos/services/transaction_setting_services.dart';
import 'package:pos/utils/formatter.dart';

class TransactionSettingsPage extends StatefulWidget {
  final int outletId;
  final String? outletName;

  const TransactionSettingsPage({
    Key? key,
    required this.outletId,
    this.outletName,
  }) : super(key: key);

  @override
  State<TransactionSettingsPage> createState() =>
      _TransactionSettingsPageState();
}

class _TransactionSettingsPageState extends State<TransactionSettingsPage> {
  final TransactionSettingService _service = TransactionSettingService();

  bool _isLoading = true;
  bool _isSaving = false;
  TransactionSetting? _settings;
  TransactionSetting? _editedSettings;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);
    try {
      final settings = await _service.getSettingsByOutlet(widget.outletId);
      setState(() {
        _settings = settings;
        _editedSettings = settings;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackbar('Gagal memuat pengaturan, periksa koneksi anda.');
    }
  }

  Future<void> _saveSettings() async {
    if (_editedSettings == null) return;

    setState(() => _isSaving = true);
    try {
      final updated = await _service.updateSettings(
        widget.outletId,
        _editedSettings!,
      );
      setState(() {
        _settings = updated;
        _editedSettings = updated;
        _isSaving = false;
      });
      _showSuccessSnackbar('Pengaturan berhasil disimpan!');
    } catch (e) {
      setState(() => _isSaving = false);
      _showErrorSnackbar('Gagal menyimpan: $e');
    }
  }

  Future<void> _resetSettings() async {
    final confirm = await _showConfirmDialog(
      'Reset Pengaturan',
      'Apakah Anda yakin ingin mereset ke pengaturan default? Tindakan ini tidak dapat dibatalkan.',
    );

    if (confirm != true) return;

    setState(() => _isSaving = true);
    try {
      final reset = await _service.resetSettings(widget.outletId);
      setState(() {
        _settings = reset;
        _editedSettings = reset;
        _isSaving = false;
      });
      _showSuccessSnackbar('Pengaturan berhasil direset!');
    } catch (e) {
      setState(() => _isSaving = false);
      _showErrorSnackbar('Gagal reset: $e');
    }
  }

  void _showSuccessSnackbar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle_outline, color: Colors.white),
            SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: EdgeInsets.all(16),
      ),
    );
  }

  void _showErrorSnackbar(String message) {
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

  Future<bool?> _showConfirmDialog(String title, String content) {
    return showDialog<bool>(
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
                Expanded(child: Text(title)),
              ],
            ),
            content: Text(content, style: TextStyle(color: Colors.grey[700])),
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
                  backgroundColor: Colors.orange,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Ya, Reset',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          'Pengaturan Transaksi',
          style: TextStyle(
            color: Colors.grey[800],
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: RefreshIndicator(
        onRefresh: _loadSettings,
        child: SingleChildScrollView(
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
                        Icons.settings_outlined,
                        size: 60,
                        color: Colors.cyan,
                      ),
                    ),
                    SizedBox(height: 16),
                    Text(
                      widget.outletName ?? 'Outlet #${widget.outletId}',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Kelola pengaturan transaksi dan kebijakan outlet',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),

              // Content Section
              _isLoading
                  ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.cyan,
                          ),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Memuat data...',
                          style: TextStyle(color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  )
                  : _settings == null
                  ? _buildErrorState()
                  : _buildContent(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline,
                size: 80,
                color: Colors.grey[400],
              ),
            ),
            SizedBox(height: 24),
            Text(
              'Gagal Memuat Pengaturan',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            SizedBox(height: 12),
            Text(
              'Terjadi kesalahan saat memuat data.\nSilakan coba lagi.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
            SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadSettings,
              icon: Icon(Icons.refresh, color: Colors.white),
              label: Text('Coba Lagi', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRefundSection(),
        SizedBox(height: 16),
        _buildOrderSection(),
        SizedBox(height: 16),
        _buildSummaryCard(),
        SizedBox(height: 80), // Space for floating buttons
      ],
    );
  }

  Widget _buildRefundSection() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.refresh, color: Colors.blue, size: 24),
                ),
                SizedBox(width: 16),
                Text(
                  'Pengaturan Refund',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                _buildNumberField(
                  'Batas Waktu Pengajuan Refund (Hari)',
                  _editedSettings!.refundDays,
                  (value) =>
                      _editedSettings = _editedSettings!.copyWith(
                        refundDays: value,
                      ),
                  'Pelanggan dapat mengajukan refund dalam ${_editedSettings!.refundDays} hari setelah transaksi',
                  min: 0,
                  max: 365,
                ),
                SizedBox(height: 16),
                _buildNumberField(
                  'Maksimal Persentase Refund (%)',
                  _editedSettings!.maxRefundPercentage,
                  (value) =>
                      _editedSettings = _editedSettings!.copyWith(
                        maxRefundPercentage: value,
                      ),
                  'Maksimal ${_editedSettings!.maxRefundPercentage}% dari nilai transaksi dapat di-refund',
                  min: 0,
                  max: 100,
                ),
                SizedBox(height: 20),
                Divider(height: 1, color: Colors.grey[200]),
                SizedBox(height: 12),
                _buildSwitchTile(
                  'Wajibkan alasan saat mengajukan refund',
                  _editedSettings!.requireRefundReason,
                  (value) => setState(() {
                    _editedSettings = _editedSettings!.copyWith(
                      requireRefundReason: value,
                    );
                  }),
                ),
                SizedBox(height: 8),
                _buildSwitchTile(
                  'Otomatis menyetujui refund (tanpa approval manual)',
                  _editedSettings!.autoRefundApproval,
                  (value) => setState(() {
                    _editedSettings = _editedSettings!.copyWith(
                      autoRefundApproval: value,
                    );
                  }),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSection() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.shopping_cart,
                    color: Colors.orange,
                    size: 24,
                  ),
                ),
                SizedBox(width: 16),
                Text(
                  'Pengaturan Pesanan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                _buildNumberField(
                  'Batas Waktu Pembatalan Pesanan (Hari)',
                  _editedSettings!.cancellationDays,
                  (value) =>
                      _editedSettings = _editedSettings!.copyWith(
                        cancellationDays: value,
                      ),
                  'Pesanan dapat dibatalkan dalam ${_editedSettings!.cancellationDays} hari setelah pemesanan',
                  min: 0,
                  max: 30,
                ),
                SizedBox(height: 16),
                _buildNumberField(
                  'Auto-Complete Pesanan (Jam)',
                  _editedSettings!.autoCompleteHours,
                  (value) =>
                      _editedSettings = _editedSettings!.copyWith(
                        autoCompleteHours: value,
                      ),
                  'Pesanan otomatis selesai setelah ${_editedSettings!.autoCompleteHours} jam jika tidak ada keluhan',
                  min: 0,
                  max: 720,
                ),
                SizedBox(height: 16),
                _buildCurrencyField(
                  'Minimal Nilai Pesanan',
                  _editedSettings!.minOrderAmount,
                  (value) =>
                      _editedSettings = _editedSettings!.copyWith(
                        minOrderAmount: value,
                      ),
                  'Minimal pembelian ${formatter(_editedSettings!.minOrderAmount)}',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNumberField(
    String label,
    int value,
    Function(int) onChanged,
    String helper, {
    int min = 0,
    int max = 999,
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
          initialValue: value.toString(),
          keyboardType: TextInputType.number,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.cyan, width: 2),
            ),
            helperText: helper,
            helperMaxLines: 2,
            helperStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          onChanged: (val) {
            final intVal = int.tryParse(val) ?? value;
            if (intVal >= min && intVal <= max) {
              setState(() => onChanged(intVal));
            }
          },
        ),
      ],
    );
  }

  Widget _buildCurrencyField(
    String label,
    double value,
    Function(double) onChanged,
    String helper,
  ) {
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
          initialValue: value.toStringAsFixed(0),
          keyboardType: TextInputType.number,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.cyan, width: 2),
            ),
            prefixText: 'Rp ',
            helperText: helper,
            helperMaxLines: 2,
            helperStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          onChanged: (val) {
            final doubleVal = double.tryParse(val) ?? value;
            setState(() => onChanged(doubleVal));
          },
        ),
      ],
    );
  }

  Widget _buildSwitchTile(String title, bool value, Function(bool) onChanged) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: TextStyle(fontSize: 14, color: Colors.grey[800]),
        ),
        value: value,
        onChanged: onChanged,
        activeColor: Colors.cyan,
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  Widget _buildSummaryCard() {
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Header
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.cyan.withOpacity(0.05),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.cyan.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(Icons.summarize, color: Colors.cyan, size: 24),
                ),
                SizedBox(width: 16),
                Text(
                  'Ringkasan Kebijakan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[800],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              children: [
                _buildSummaryItem(
                  Icons.access_time,
                  'Pelanggan dapat mengajukan refund dalam ${_editedSettings!.refundDays} hari',
                ),
                SizedBox(height: 12),
                _buildSummaryItem(
                  Icons.cancel_outlined,
                  'Pesanan dapat dibatalkan dalam ${_editedSettings!.cancellationDays} hari',
                ),
                SizedBox(height: 12),
                _buildSummaryItem(
                  Icons.check_circle_outline,
                  'Pesanan otomatis selesai setelah ${_editedSettings!.autoCompleteHours} jam',
                ),
                SizedBox(height: 12),
                _buildSummaryItem(
                  Icons.shopping_bag_outlined,
                  'Minimal pembelian: ${formatter(_editedSettings!.minOrderAmount)}',
                ),
                SizedBox(height: 12),
                _buildSummaryItem(
                  Icons.percent,
                  'Maksimal refund: ${_editedSettings!.maxRefundPercentage}% dari nilai transaksi',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.cyan),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.4,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActions() {
    return Container(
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
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: _isSaving ? null : _resetSettings,
              icon: Icon(Icons.refresh, size: 20),
              label: Text('Reset', style: TextStyle(fontSize: 15)),
              style: OutlinedButton.styleFrom(
                padding: EdgeInsets.symmetric(vertical: 14),
                side: BorderSide(color: Colors.grey[300]!),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _saveSettings,
              icon:
                  _isSaving
                      ? SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                      : Icon(Icons.save, size: 20),
              label: Text(
                _isSaving ? 'Menyimpan...' : 'Simpan',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.cyan,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
