// lib/screens/asset_disposal_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/controller/fixed_asset_controller.dart';
import 'package:pos/models/FixedAsset.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class AssetDisposalScreen extends StatefulWidget {
  final FixedAsset asset;

  const AssetDisposalScreen({Key? key, required this.asset}) : super(key: key);

  @override
  State<AssetDisposalScreen> createState() => _AssetDisposalScreenState();
}

class _AssetDisposalScreenState extends State<AssetDisposalScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _disposalValueController;
  late TextEditingController _reasonController;
  late TextEditingController _buyerNameController;
  late TextEditingController _invoiceNumberController;

  String _disposalType = 'write_off';
  DateTime _disposalDate = DateTime.now();

  // Red Color Scheme for Disposal
  static const Color primaryRed = Color(0xFFEF4444);
  static const Color darkRed = Color(0xFFDC2626);
  static const Color backgroundRed = Color(0xFFFEE2E2);

  final Map<String, String> _disposalTypeLabels = {
    'sale': 'Penjualan',
    'write_off': 'Write-off (Rusak/Hilang)',
    'trade_in': 'Tukar Tambah',
    'donation': 'Donasi',
  };

  final Map<String, IconData> _disposalTypeIcons = {
    'sale': Icons.sell_outlined,
    'write_off': Icons.delete_forever_outlined,
    'trade_in': Icons.compare_arrows_outlined,
    'donation': Icons.volunteer_activism_outlined,
  };

  double? _gainLoss;

  @override
  void initState() {
    super.initState();

    _disposalValueController = TextEditingController(text: '0');
    _reasonController = TextEditingController();
    _buyerNameController = TextEditingController();
    _invoiceNumberController = TextEditingController();

    _disposalValueController.addListener(_calculateGainLoss);
  }

  @override
  void dispose() {
    _disposalValueController.dispose();
    _reasonController.dispose();
    _buyerNameController.dispose();
    _invoiceNumberController.dispose();
    super.dispose();
  }

  void _calculateGainLoss() {
    final disposalValue = double.tryParse(_disposalValueController.text);
    if (disposalValue != null) {
      setState(() {
        _gainLoss = disposalValue - widget.asset.bookValue;
      });
    } else {
      setState(() {
        _gainLoss = null;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _disposalDate,
      firstDate: widget.asset.purchaseDate,
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryRed,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _disposalDate = picked;
      });
    }
  }

  Future<void> _showConfirmationDialog() async {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: primaryRed.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.warning_amber, color: primaryRed, size: 24),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Konfirmasi Disposal',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: backgroundRed,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: primaryRed),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.error_outline, color: primaryRed, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PERHATIAN!',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: darkRed,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Tindakan ini tidak dapat dibatalkan!',
                                style: TextStyle(color: darkRed, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.inventory_2_outlined,
                              size: 16,
                              color: primaryRed,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Detail Disposal:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        _buildDialogDetailRow('Asset', widget.asset.assetName),
                        _buildDialogDetailRow('Kode', widget.asset.assetCode),
                        _buildDialogDetailRow(
                          'Tipe',
                          _disposalTypeLabels[_disposalType] ?? _disposalType,
                        ),
                        _buildDialogDetailRow(
                          'Tanggal',
                          DateFormat('dd MMM yyyy').format(_disposalDate),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          _gainLoss! >= 0 ? Color(0xFFD1FAE5) : backgroundRed,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _gainLoss! >= 0 ? Color(0xFF10B981) : primaryRed,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildDialogDetailRow(
                          'Nilai Buku',
                          currencyFormat.format(widget.asset.bookValue),
                        ),
                        _buildDialogDetailRow(
                          'Nilai Disposal',
                          currencyFormat.format(
                            double.parse(_disposalValueController.text),
                          ),
                        ),
                        Divider(height: 16, color: Colors.grey[400]),
                        _buildDialogDetailRow(
                          _gainLoss! >= 0 ? 'Gain (Untung)' : 'Loss (Rugi)',
                          currencyFormat.format(_gainLoss!.abs()),
                          valueColor:
                              _gainLoss! >= 0 ? Color(0xFF10B981) : primaryRed,
                          isBold: true,
                        ),
                      ],
                    ),
                  ),
                  if (_reasonController.text.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Alasan:',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: Text(
                        _reasonController.text,
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.help_outline,
                        size: 18,
                        color: Colors.grey[600],
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Asset tidak dapat digunakan lagi setelah disposal. Lanjutkan?',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context, false),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  side: BorderSide(color: Colors.grey[300]!),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text('Batal', style: TextStyle(color: Colors.grey[700])),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryRed,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Ya, Disposal',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (confirmed == true) {
      _submit();
    }
  }

  Widget _buildDialogDetailRow(
    String label,
    String value, {
    Color? valueColor,
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[600], fontSize: 11),
            ),
          ),
          Text(': ', style: TextStyle(color: Colors.grey[600], fontSize: 11)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
                color: valueColor ?? Colors.grey[800],
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit() async {
    final controller = context.read<FixedAssetController>();

    final disposalData = {
      'disposal_date': _disposalDate.toIso8601String().split('T')[0],
      'disposal_type': _disposalType,
      'disposal_value': double.parse(_disposalValueController.text),
      'reason': _reasonController.text.isEmpty ? null : _reasonController.text,
      'buyer_name':
          _buyerNameController.text.isEmpty ? null : _buyerNameController.text,
      'invoice_number':
          _invoiceNumberController.text.isEmpty
              ? null
              : _invoiceNumberController.text,
    };

    final message = await controller.disposeAsset(
      widget.asset.id,
      disposalData,
    );

    if (!mounted) return;

    if (controller.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.error_outline, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text(controller.error!)),
            ],
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      controller.clearError();
    } else if (message.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      Navigator.pop(context);
      Navigator.pop(context); // Back to list
    }
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          'Disposal Asset',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryRed,
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Consumer<FixedAssetController>(
        builder: (context, controller, _) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                // Asset Info Card with Red Theme
                _buildCard(
                  gradient: LinearGradient(
                    colors: [primaryRed, darkRed],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              Icons.delete_forever,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  widget.asset.assetName,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Kode: ${widget.asset.assetCode}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      Divider(height: 24, color: Colors.white.withOpacity(0.3)),
                      Row(
                        children: [
                          Expanded(
                            child: _buildInfoItem(
                              'Nilai Buku',
                              currencyFormat.format(widget.asset.bookValue),
                              Icons.account_balance_wallet_outlined,
                            ),
                          ),
                          Container(
                            width: 1,
                            height: 40,
                            color: Colors.white.withOpacity(0.3),
                          ),
                          Expanded(
                            child: _buildInfoItem(
                              'Akum. Depresiasi',
                              currencyFormat.format(
                                widget.asset.accumulatedDepreciation,
                              ),
                              Icons.trending_down_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Warning Card
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: backgroundRed,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: primaryRed.withOpacity(0.3)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.warning_amber, color: primaryRed, size: 24),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Peringatan Penting',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: darkRed,
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Disposal akan menghapus asset dari daftar aktif dan tidak dapat dibatalkan. Pastikan semua data sudah benar.',
                              style: TextStyle(color: darkRed, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Disposal Details Section
                _buildSectionHeader(
                  icon: Icons.settings_outlined,
                  title: 'Detail Disposal',
                  color: primaryRed,
                ),
                const SizedBox(height: 12),

                _buildCard(
                  child: Column(
                    children: [
                      _buildDropdownField(
                        value: _disposalType,
                        label: 'Tipe Disposal',
                        icon: Icons.category_outlined,
                        isRequired: true,
                        items:
                            _disposalTypeLabels.entries.map((entry) {
                              return DropdownMenuItem(
                                value: entry.key,
                                child: Row(
                                  children: [
                                    Icon(
                                      _disposalTypeIcons[entry.key],
                                      size: 18,
                                      color: primaryRed,
                                    ),
                                    SizedBox(width: 8),
                                    Text(entry.value),
                                  ],
                                ),
                              );
                            }).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _disposalType = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      _buildDateField(
                        label: 'Tanggal Disposal',
                        icon: Icons.calendar_today_outlined,
                        isRequired: true,
                        date: _disposalDate,
                        onTap: () => _selectDate(context),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(
                        controller: _disposalValueController,
                        label: 'Nilai Disposal',
                        icon: Icons.attach_money_outlined,
                        isRequired: true,
                        prefixText: 'Rp ',
                        helperText:
                            'Harga jual atau nilai salvage (0 jika write-off)',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nilai disposal harus diisi';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Nilai tidak valid';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                // Gain/Loss Indicator
                if (_gainLoss != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors:
                            _gainLoss! >= 0
                                ? [Color(0xFF10B981), Color(0xFF059669)]
                                : [primaryRed, darkRed],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: (_gainLoss! >= 0
                                  ? Color(0xFF10B981)
                                  : primaryRed)
                              .withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            _gainLoss! >= 0
                                ? Icons.trending_up
                                : Icons.trending_down,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _gainLoss! >= 0
                                    ? 'Gain on Disposal'
                                    : 'Loss on Disposal',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white.withOpacity(0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(height: 4),
                              FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  currencyFormat.format(_gainLoss!.abs()),
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Nilai Disposal ${_gainLoss! >= 0 ? 'lebih tinggi' : 'lebih rendah'} dari Nilai Buku',
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Additional Info Section
                if (_disposalType == 'sale' || _disposalType == 'trade_in') ...[
                  const SizedBox(height: 24),
                  _buildSectionHeader(
                    icon: Icons.business_outlined,
                    title: 'Informasi Pembeli',
                    color: Color(0xFF3B82F6),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    child: Column(
                      children: [
                        _buildTextField(
                          controller: _buyerNameController,
                          label: 'Nama Pembeli',
                          icon: Icons.person_outline,
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _invoiceNumberController,
                          label: 'Nomor Invoice',
                          icon: Icons.receipt_long_outlined,
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Reason Section
                _buildSectionHeader(
                  icon: Icons.description_outlined,
                  title:
                      _disposalType == 'write_off'
                          ? 'Alasan Disposal (Wajib)'
                          : 'Keterangan',
                  color: Color(0xFF6366F1),
                ),
                const SizedBox(height: 12),

                _buildCard(
                  child: TextFormField(
                    controller: _reasonController,
                    decoration: InputDecoration(
                      hintText: 'Jelaskan alasan disposal...',
                      hintStyle: TextStyle(
                        color: Colors.grey[400],
                        fontSize: 13,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                    ),
                    maxLines: 4,
                    style: TextStyle(fontSize: 13, color: Colors.grey[800]),
                    validator: (value) {
                      if (_disposalType == 'write_off' &&
                          (value == null || value.isEmpty)) {
                        return 'Alasan write-off harus diisi';
                      }
                      return null;
                    },
                  ),
                ),

                const SizedBox(height: 32),

                // Submit Button
                Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: primaryRed.withOpacity(0.3),
                        blurRadius: 12,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed:
                        controller.isLoading
                            ? null
                            : () {
                              if (_formKey.currentState!.validate()) {
                                _showConfirmationDialog();
                              }
                            },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryRed,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    child:
                        controller.isLoading
                            ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delete_forever, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Disposal Asset',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCard({Widget? child, Gradient? gradient}) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: gradient == null ? Colors.white : null,
        gradient: gradient,
        borderRadius: BorderRadius.circular(12),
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

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Icon(icon, color: Colors.white.withOpacity(0.9), size: 20),
          SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isRequired = false,
    String? prefixText,
    String? helperText,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        labelStyle: TextStyle(fontSize: 13, color: Colors.grey[700]),
        prefixIcon: Icon(icon, size: 20, color: primaryRed),
        prefixText: prefixText,
        helperText: helperText,
        helperStyle: TextStyle(fontSize: 11, color: Colors.grey[600]),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryRed, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.red[300]!),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: TextStyle(fontSize: 13, color: Colors.grey[800]),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
    );
  }

  Widget _buildDropdownField({
    required String value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
    bool isRequired = false,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        labelStyle: TextStyle(fontSize: 13, color: Colors.grey[700]),
        prefixIcon: Icon(icon, size: 20, color: primaryRed),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: primaryRed, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      style: TextStyle(fontSize: 13, color: Colors.grey[800]),
      items: items,
      onChanged: onChanged,
    );
  }

  Widget _buildDateField({
    required String label,
    required IconData icon,
    required DateTime date,
    required VoidCallback onTap,
    bool isRequired = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: isRequired ? '$label *' : label,
          labelStyle: TextStyle(fontSize: 13, color: Colors.grey[700]),
          prefixIcon: Icon(icon, size: 20, color: primaryRed),
          suffixIcon: Icon(Icons.calendar_today, size: 18, color: primaryRed),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[300]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: primaryRed, width: 2),
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
        child: Text(
          DateFormat('dd MMM yyyy').format(date),
          style: TextStyle(fontSize: 13, color: Colors.grey[800]),
        ),
      ),
    );
  }
}
