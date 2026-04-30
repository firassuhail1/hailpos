import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/controller/fixed_asset_controller.dart';
import 'package:pos/models/FixedAsset.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class AssetAdjustmentScreen extends StatefulWidget {
  final FixedAsset asset;

  const AssetAdjustmentScreen({Key? key, required this.asset})
    : super(key: key);

  @override
  State<AssetAdjustmentScreen> createState() => _AssetAdjustmentScreenState();
}

class _AssetAdjustmentScreenState extends State<AssetAdjustmentScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _usefulLifeController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _salvageValueController;
  late TextEditingController _reasonController;

  late String _depreciationMethod;
  bool _isRetroactive = false;

  // Cyan Color Scheme
  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color darkCyan = Color(0xFF0097A7);
  // static const Color backgroundCyan = Color(0xFFE0F7FA);

  // Track which fields are being adjusted
  bool _adjustUsefulLife = false;
  bool _adjustPurchasePrice = false;
  bool _adjustSalvageValue = false;
  bool _adjustDepreciationMethod = false;

  @override
  void initState() {
    super.initState();

    _usefulLifeController = TextEditingController(
      text: widget.asset.usefulLifeYears.toString(),
    );
    _purchasePriceController = TextEditingController(
      text: widget.asset.purchasePrice.toString(),
    );
    _salvageValueController = TextEditingController(
      text: widget.asset.salvageValue.toString(),
    );
    _reasonController = TextEditingController();
    _depreciationMethod = widget.asset.depreciationMethod;
  }

  @override
  void dispose() {
    _usefulLifeController.dispose();
    _purchasePriceController.dispose();
    _salvageValueController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _showConfirmationDialog() async {
    final currencyFormat = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    List<String> changes = [];

    if (_adjustUsefulLife &&
        int.parse(_usefulLifeController.text) != widget.asset.usefulLifeYears) {
      changes.add(
        'Umur Ekonomis: ${widget.asset.usefulLifeYears} tahun → ${_usefulLifeController.text} tahun',
      );
    }

    if (_adjustPurchasePrice &&
        double.parse(_purchasePriceController.text) !=
            widget.asset.purchasePrice) {
      changes.add(
        'Harga Beli: ${currencyFormat.format(widget.asset.purchasePrice)} → ${currencyFormat.format(double.parse(_purchasePriceController.text))}',
      );
    }

    if (_adjustSalvageValue &&
        double.parse(_salvageValueController.text) !=
            widget.asset.salvageValue) {
      changes.add(
        'Nilai Sisa: ${currencyFormat.format(widget.asset.salvageValue)} → ${currencyFormat.format(double.parse(_salvageValueController.text))}',
      );
    }

    if (_adjustDepreciationMethod &&
        _depreciationMethod != widget.asset.depreciationMethod) {
      changes.add(
        'Metode Depresiasi: ${_getDepreciationLabel(widget.asset.depreciationMethod)} → ${_getDepreciationLabel(_depreciationMethod)}',
      );
    }

    if (changes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.white),
              SizedBox(width: 12),
              Expanded(child: Text('Tidak ada perubahan yang dilakukan')),
            ],
          ),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );
      return;
    }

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
                    color: primaryCyan.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.check_circle_outline,
                    color: primaryCyan,
                    size: 24,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Konfirmasi Adjustment',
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
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryCyan.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: primaryCyan.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.edit_note, color: primaryCyan, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Perubahan yang akan dilakukan:',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: primaryCyan,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        ...changes.map(
                          (change) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '• ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    change,
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color:
                          _isRetroactive
                              ? Color(0xFFFEF3C7)
                              : Color(0xFFDCEDFF),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            _isRetroactive
                                ? Color(0xFFF59E0B)
                                : Color(0xFF3B82F6),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          _isRetroactive
                              ? Icons.warning_amber
                              : Icons.info_outline,
                          color:
                              _isRetroactive
                                  ? Color(0xFFF59E0B)
                                  : Color(0xFF3B82F6),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isRetroactive ? 'RETROACTIVE' : 'PROSPECTIVE',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      _isRetroactive
                                          ? Color(0xFFF59E0B)
                                          : Color(0xFF3B82F6),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                _isRetroactive
                                    ? 'Semua history depresiasi akan dihitung ulang dari awal'
                                    : 'Perubahan berlaku mulai bulan depan, history tidak berubah',
                                style: TextStyle(
                                  fontSize: 11,
                                  color:
                                      _isRetroactive
                                          ? Color(0xFF92400E)
                                          : Color(0xFF1E40AF),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Alasan:',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: Text(
                      _reasonController.text,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ),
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
                          'Apakah Anda yakin ingin melanjutkan?',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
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
                  backgroundColor: primaryCyan,
                  padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  'Ya, Lanjutkan',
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

  Future<void> _submit() async {
    final controller = context.read<FixedAssetController>();

    final adjustmentData = <String, dynamic>{
      'reason': _reasonController.text,
      'is_retroactive': _isRetroactive,
    };

    if (_adjustUsefulLife &&
        int.parse(_usefulLifeController.text) != widget.asset.usefulLifeYears) {
      adjustmentData['useful_life_years'] = int.parse(
        _usefulLifeController.text,
      );
    }

    if (_adjustPurchasePrice &&
        double.parse(_purchasePriceController.text) !=
            widget.asset.purchasePrice) {
      adjustmentData['purchase_price'] = double.parse(
        _purchasePriceController.text,
      );
    }

    if (_adjustSalvageValue &&
        double.parse(_salvageValueController.text) !=
            widget.asset.salvageValue) {
      adjustmentData['salvage_value'] = double.parse(
        _salvageValueController.text,
      );
    }

    if (_adjustDepreciationMethod &&
        _depreciationMethod != widget.asset.depreciationMethod) {
      adjustmentData['depreciation_method'] = _depreciationMethod;
    }

    final message = await controller.adjustAsset(
      widget.asset.id,
      adjustmentData,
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
    }
  }

  String _getDepreciationLabel(String method) {
    return method == 'straight_line' ? 'Garis Lurus' : 'Saldo Menurun';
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
          'Asset Adjustment',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: primaryCyan,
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
                // Asset Info Card
                _buildCard(
                  gradient: LinearGradient(
                    colors: [primaryCyan, darkCyan],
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
                              Icons.inventory_2,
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
                              'Depresiasi/Bulan',
                              currencyFormat.format(
                                widget.asset.monthlyDepreciation,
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
                    color: Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Color(0xFFF59E0B).withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber,
                        color: Color(0xFFF59E0B),
                        size: 24,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Perhatian',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF92400E),
                                fontSize: 14,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Adjustment akan mempengaruhi perhitungan depresiasi. Pastikan data yang diinput sudah benar.',
                              style: TextStyle(
                                color: Color(0xFF92400E),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Adjustment Options Section
                _buildSectionHeader(
                  icon: Icons.tune_outlined,
                  title: 'Pilih Parameter yang Akan Disesuaikan',
                  color: Color(0xFF3B82F6),
                ),
                const SizedBox(height: 12),

                // Useful Life Adjustment
                _buildAdjustmentCard(
                  isEnabled: _adjustUsefulLife,
                  onChanged:
                      (value) =>
                          setState(() => _adjustUsefulLife = value ?? false),
                  title: 'Umur Ekonomis',
                  icon: Icons.access_time_outlined,
                  currentValue: '${widget.asset.usefulLifeYears} tahun',
                  color: Color(0xFF10B981),
                  child:
                      _adjustUsefulLife
                          ? _buildTextField(
                            controller: _usefulLifeController,
                            label: 'Umur Ekonomis Baru (Tahun)',
                            icon: Icons.calendar_month_outlined,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (value) {
                              if (_adjustUsefulLife) {
                                if (value == null || value.isEmpty) {
                                  return 'Umur ekonomis harus diisi';
                                }
                                final years = int.tryParse(value);
                                if (years == null || years < 1) {
                                  return 'Minimal 1 tahun';
                                }
                              }
                              return null;
                            },
                          )
                          : SizedBox.shrink(),
                ),
                const SizedBox(height: 12),

                // Purchase Price Adjustment
                _buildAdjustmentCard(
                  isEnabled: _adjustPurchasePrice,
                  onChanged:
                      (value) =>
                          setState(() => _adjustPurchasePrice = value ?? false),
                  title: 'Harga Beli',
                  icon: Icons.shopping_cart_outlined,
                  currentValue: currencyFormat.format(
                    widget.asset.purchasePrice,
                  ),
                  color: Color(0xFF8B5CF6),
                  child:
                      _adjustPurchasePrice
                          ? _buildTextField(
                            controller: _purchasePriceController,
                            label: 'Harga Beli Baru',
                            icon: Icons.attach_money_outlined,
                            prefixText: 'Rp ',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (value) {
                              if (_adjustPurchasePrice) {
                                if (value == null || value.isEmpty) {
                                  return 'Harga beli harus diisi';
                                }
                                if (double.tryParse(value) == null) {
                                  return 'Harga tidak valid';
                                }
                              }
                              return null;
                            },
                          )
                          : SizedBox.shrink(),
                ),
                const SizedBox(height: 12),

                // Salvage Value Adjustment
                _buildAdjustmentCard(
                  isEnabled: _adjustSalvageValue,
                  onChanged:
                      (value) =>
                          setState(() => _adjustSalvageValue = value ?? false),
                  title: 'Nilai Sisa',
                  icon: Icons.savings_outlined,
                  currentValue: currencyFormat.format(
                    widget.asset.salvageValue,
                  ),
                  color: Color(0xFF06B6D4),
                  child:
                      _adjustSalvageValue
                          ? _buildTextField(
                            controller: _salvageValueController,
                            label: 'Nilai Sisa Baru',
                            icon: Icons.attach_money_outlined,
                            prefixText: 'Rp ',
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            validator: (value) {
                              if (_adjustSalvageValue) {
                                if (value != null && value.isNotEmpty) {
                                  if (double.tryParse(value) == null) {
                                    return 'Nilai tidak valid';
                                  }
                                }
                              }
                              return null;
                            },
                          )
                          : SizedBox.shrink(),
                ),
                const SizedBox(height: 12),

                // Depreciation Method Adjustment
                _buildAdjustmentCard(
                  isEnabled: _adjustDepreciationMethod,
                  onChanged:
                      (value) => setState(
                        () => _adjustDepreciationMethod = value ?? false,
                      ),
                  title: 'Metode Depresiasi',
                  icon: Icons.calculate_outlined,
                  currentValue: _getDepreciationLabel(
                    widget.asset.depreciationMethod,
                  ),
                  color: Color(0xFFF59E0B),
                  child:
                      _adjustDepreciationMethod
                          ? _buildDropdownField(
                            value: _depreciationMethod,
                            label: 'Metode Depresiasi Baru',
                            icon: Icons.functions_outlined,
                            items: [
                              DropdownMenuItem(
                                value: 'straight_line',
                                child: Text('Garis Lurus (Straight Line)'),
                              ),
                              DropdownMenuItem(
                                value: 'declining_balance',
                                child: Text('Saldo Menurun'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setState(() => _depreciationMethod = value);
                              }
                            },
                          )
                          : SizedBox.shrink(),
                ),
                const SizedBox(height: 24),

                // Retroactive Section
                _buildSectionHeader(
                  icon: Icons.history_outlined,
                  title: 'Tipe Adjustment',
                  color: Color(0xFFEF4444),
                ),
                const SizedBox(height: 12),

                _buildCard(
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Row(
                          children: [
                            Icon(
                              _isRetroactive
                                  ? Icons.replay_outlined
                                  : Icons.play_arrow_outlined,
                              color:
                                  _isRetroactive
                                      ? Color(0xFFF59E0B)
                                      : Color(0xFF3B82F6),
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Retroactive Adjustment',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 14,
                                color: Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: EdgeInsets.only(top: 8, left: 28),
                          child: Text(
                            _isRetroactive
                                ? 'Semua history depresiasi akan dihitung ulang dari awal'
                                : 'Perubahan berlaku mulai bulan depan, history tidak berubah',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                          ),
                        ),
                        value: _isRetroactive,
                        onChanged:
                            (value) => setState(() => _isRetroactive = value),
                        activeColor: Color(0xFFF59E0B),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Reason Section
                _buildSectionHeader(
                  icon: Icons.description_outlined,
                  title: 'Alasan Adjustment',
                  color: Color(0xFF6366F1),
                ),
                const SizedBox(height: 12),

                _buildCard(
                  child: TextFormField(
                    controller: _reasonController,
                    decoration: InputDecoration(
                      hintText: 'Jelaskan mengapa dilakukan adjustment...',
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
                      if (value == null || value.isEmpty) {
                        return 'Alasan harus diisi';
                      }
                      if (value.length < 10) {
                        return 'Alasan minimal 10 karakter';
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
                        color: primaryCyan.withOpacity(0.3),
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
                      backgroundColor: primaryCyan,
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
                                Icon(Icons.save_outlined, color: Colors.white),
                                SizedBox(width: 8),
                                Text(
                                  'Simpan Adjustment',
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
              fontSize: 11,
              color: Colors.white.withOpacity(0.8),
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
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

  Widget _buildAdjustmentCard({
    required bool isEnabled,
    required Function(bool?) onChanged,
    required String title,
    required IconData icon,
    required String currentValue,
    required Color color,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isEnabled ? color.withOpacity(0.3) : Colors.grey[200]!,
          width: isEnabled ? 2 : 1,
        ),
        boxShadow: [
          if (isEnabled)
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
        ],
      ),
      child: Column(
        children: [
          CheckboxListTile(
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: color,
            value: isEnabled,
            onChanged: onChanged,
            title: Row(
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isEnabled ? color : Colors.grey[600],
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: isEnabled ? Colors.grey[800] : Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Padding(
              padding: EdgeInsets.only(top: 4, left: 30),
              child: Text(
                'Saat ini: $currentValue',
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ),
          ),
          if (isEnabled) ...[
            Divider(height: 1, color: Colors.grey[200]),
            Padding(padding: EdgeInsets.all(16), child: child),
          ],
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? prefixText,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14),
        prefixIcon: Icon(icon, color: primaryCyan, size: 22),
        prefixText: prefixText,
        prefixStyle: TextStyle(
          color: Colors.grey[700],
          fontWeight: FontWeight.w600,
        ),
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
          borderSide: BorderSide(color: primaryCyan, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red[300]!),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[800],
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildDropdownField({
    required String value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<String>> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14),
        prefixIcon: Icon(icon, color: primaryCyan, size: 22),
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
          borderSide: BorderSide(color: primaryCyan, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      items: items,
      onChanged: onChanged,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[800],
        fontWeight: FontWeight.w500,
      ),
      dropdownColor: Colors.white,
      icon: Icon(Icons.arrow_drop_down, color: primaryCyan),
    );
  }
}
