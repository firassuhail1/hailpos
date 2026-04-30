// lib/screens/fixed_asset_form_screen.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_multi_formatter/flutter_multi_formatter.dart';
import 'package:pos/controller/fixed_asset_controller.dart';
import 'package:pos/models/FixedAsset.dart';
import 'package:pos/models/Outlet.dart';
import 'package:pos/models/MainCashBalance.dart';
import 'package:pos/services/main_cash_balance_services.dart';
import 'package:pos/services/outlet_services.dart';
import 'package:pos/utils/formatter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class FixedAssetFormScreen extends StatefulWidget {
  final FixedAsset? asset;

  const FixedAssetFormScreen({Key? key, this.asset}) : super(key: key);

  @override
  State<FixedAssetFormScreen> createState() => _FixedAssetFormScreenState();
}

class _FixedAssetFormScreenState extends State<FixedAssetFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _purchasePriceController;
  late TextEditingController _salvageValueController;
  late TextEditingController _usefulLifeController;
  late TextEditingController _descriptionController;
  late TextEditingController _serialNumberController;
  late TextEditingController _locationController;
  late TextEditingController _supplierController;
  late TextEditingController _invoiceController;

  String _assetType = 'equipment';
  String _category = 'tangible';
  String _depreciationMethod = 'straight_line';
  String _fundingSource = 'cash';
  DateTime _purchaseDate = DateTime.now();
  DateTime? _warrantyEndDate;

  // Cyan Color Scheme (sama dengan list screen)
  static const Color primaryCyan = Color(0xFF00BCD4);
  // static const Color darkCyan = Color(0xFF0097A7);
  // static const Color backgroundCyan = Color(0xFFE0F7FA);

  final Map<String, String> _assetTypeLabels = {
    'property': 'Properti',
    'equipment': 'Peralatan',
    'furniture': 'Furniture',
    'vehicle': 'Kendaraan',
    'computer': 'Komputer',
    'intangible': 'Intangible',
  };

  final Map<String, String> _fundingSourceLabels = {
    'cash': 'Cash (Tunai)',
    'liability': 'Hutang',
    'equity': 'Modal Pemilik',
  };

  int _selectedOutlet = 1;
  List<Outlet>? _outlets;

  int? _selectedPaymentAccount;
  List<MainCashBalance>? _paymentAccounts;
  bool _isLoadingPaymentAccounts = false;

  bool get isEdit => widget.asset != null;

  @override
  void initState() {
    super.initState();
    fetchOutlets();
    fetchPaymentAccounts();

    if (isEdit) {
      final asset = widget.asset!;
      _nameController = TextEditingController(text: asset.assetName);
      _purchasePriceController = TextEditingController(
        text: formatter(asset.purchasePrice.toInt().toString()),
      );
      _salvageValueController = TextEditingController(
        text: formatter(asset.salvageValue.toInt().toString()),
      );
      _usefulLifeController = TextEditingController(
        text: asset.usefulLifeYears.toString(),
      );
      _descriptionController = TextEditingController(
        text: asset.description ?? '',
      );
      _serialNumberController = TextEditingController(
        text: asset.serialNumber ?? '',
      );
      _locationController = TextEditingController(text: asset.location ?? '');
      _supplierController = TextEditingController(
        text: asset.supplierName ?? '',
      );
      _invoiceController = TextEditingController(
        text: asset.purchaseInvoiceNumber ?? '',
      );

      _assetType = asset.assetType;
      _category = asset.category;
      _depreciationMethod = asset.depreciationMethod;
      _fundingSource = asset.fundingSource;
      _purchaseDate = asset.purchaseDate;
      _warrantyEndDate = asset.warrantyEndDate;
      _selectedOutlet = asset.outletId ?? 1;
      _selectedPaymentAccount = asset.paymentAccountId;
    } else {
      _nameController = TextEditingController();
      _purchasePriceController = TextEditingController();
      _salvageValueController = TextEditingController(text: '0');
      _usefulLifeController = TextEditingController(text: '5');
      _descriptionController = TextEditingController();
      _serialNumberController = TextEditingController();
      _locationController = TextEditingController();
      _supplierController = TextEditingController();
      _invoiceController = TextEditingController();
    }
  }

  Future<void> fetchOutlets() async {
    final List<Outlet> allOutlets = await OutletService().getAllOutlets();

    setState(() {
      _outlets = allOutlets;
    });
  }

  Future<void> fetchPaymentAccounts() async {
    setState(() {
      _isLoadingPaymentAccounts = true;
    });

    try {
      final List<MainCashBalance> accounts = await MainCashBalanceServices()
          .getCashAccountsByOutlet(_selectedOutlet);

      setState(() {
        _paymentAccounts = accounts;
        _isLoadingPaymentAccounts = false;

        if (_selectedPaymentAccount != null &&
            !accounts.any((acc) => acc.id == _selectedPaymentAccount)) {
          _selectedPaymentAccount = null;
        }
      });
    } catch (e) {
      setState(() {
        _isLoadingPaymentAccounts = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memuat akun pembayaran: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _purchasePriceController.dispose();
    _salvageValueController.dispose();
    _usefulLifeController.dispose();
    _descriptionController.dispose();
    _serialNumberController.dispose();
    _locationController.dispose();
    _supplierController.dispose();
    _invoiceController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isWarranty) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          isWarranty ? (_warrantyEndDate ?? DateTime.now()) : _purchaseDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: primaryCyan,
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
        if (isWarranty) {
          _warrantyEndDate = picked;
        } else {
          _purchaseDate = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final controller = context.read<FixedAssetController>();

    final data = {
      'asset_name': _nameController.text,
      'asset_type': _assetType,
      'category': _category,
      'purchase_price': double.parse(
        _purchasePriceController.text.replaceAll('.', ''),
      ),
      'purchase_date': _purchaseDate.toIso8601String().split('T')[0],
      'salvage_value': double.parse(
        _salvageValueController.text.replaceAll('.', ''),
      ),
      'useful_life_years': int.parse(_usefulLifeController.text),
      'depreciation_method': _depreciationMethod,
      'funding_source': _fundingSource,
      'outlet_id': _selectedOutlet,
      'payment_account_id':
          _fundingSource == 'cash' ? _selectedPaymentAccount : null,
      'description':
          _descriptionController.text.isEmpty
              ? null
              : _descriptionController.text,
      'serial_number':
          _serialNumberController.text.isEmpty
              ? null
              : _serialNumberController.text,
      'location':
          _locationController.text.isEmpty ? null : _locationController.text,
      'supplier_name':
          _supplierController.text.isEmpty ? null : _supplierController.text,
      'purchase_invoice_number':
          _invoiceController.text.isEmpty ? null : _invoiceController.text,
      'warranty_end_date': _warrantyEndDate?.toIso8601String().split('T')[0],
    };

    String message;
    if (isEdit) {
      message = await controller.updateAsset(widget.asset!.id, data);
    } else {
      message = await controller.createAsset(data);
    }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          isEdit ? 'Edit Asset' : 'Tambah Asset',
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
                // Header Section
                _buildSectionHeader(
                  icon: Icons.info_outline,
                  title: 'Informasi Dasar',
                  color: Color(0xFF3B82F6),
                ),
                const SizedBox(height: 16),

                _buildCard(
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _nameController,
                        label: 'Nama Asset',
                        icon: Icons.inventory_2_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Nama asset harus diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildDropdownField<String>(
                        value: _assetType,
                        label: 'Tipe Asset',
                        icon: Icons.category_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        items:
                            _assetTypeLabels.entries
                                .map(
                                  (entry) => DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _assetType = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildDropdownField<String>(
                        value: _category,
                        label: 'Kategori',
                        icon: Icons.label_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        items: const [
                          DropdownMenuItem(
                            value: 'tangible',
                            child: Text('Tangible (Berwujud)'),
                          ),
                          DropdownMenuItem(
                            value: 'intangible',
                            child: Text('Intangible (Tidak Berwujud)'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _category = value);
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _serialNumberController,
                        label: 'Serial Number',
                        icon: Icons.qr_code_2_outlined,
                        enabled: true,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Financial Section
                _buildSectionHeader(
                  icon: Icons.payments_outlined,
                  title: 'Informasi Keuangan',
                  color: Color(0xFF10B981),
                ),
                const SizedBox(height: 16),

                _buildCard(
                  child: Column(
                    children: [
                      _buildDropdownField<String>(
                        value: _fundingSource,
                        label: 'Sumber Pendanaan',
                        icon: Icons.account_balance_wallet_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        helperText: 'Pilih sumber dana pembelian asset',
                        items:
                            _fundingSourceLabels.entries
                                .map(
                                  (entry) => DropdownMenuItem(
                                    value: entry.key,
                                    child: Text(entry.value),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _fundingSource = value;
                              if (value != 'cash') {
                                _selectedPaymentAccount = null;
                              }
                            });
                          }
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _purchasePriceController,
                        label: 'Harga Beli',
                        icon: Icons.shopping_cart_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        prefixText: 'Rp ',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          CurrencyInputFormatter(
                            thousandSeparator: ThousandSeparator.Period,
                            mantissaLength: 0,
                            trailingSymbol: '',
                          ),
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Harga beli harus diisi';
                          }
                          if (double.tryParse(value) == null) {
                            return 'Harga tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildDateField(
                        label: 'Tanggal Beli',
                        icon: Icons.calendar_today_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        date: _purchaseDate,
                        onTap: () => _selectDate(context, false),
                      ),
                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _salvageValueController,
                        label: 'Nilai Sisa',
                        icon: Icons.attach_money_outlined,
                        prefixText: 'Rp ',
                        enabled: !isEdit,
                        helperText: 'Nilai aset setelah umur ekonomis habis',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          CurrencyInputFormatter(
                            thousandSeparator: ThousandSeparator.Period,
                            mantissaLength: 0,
                            trailingSymbol: '',
                          ),
                        ],
                        validator: (value) {
                          if (value != null && value.isNotEmpty) {
                            if (double.tryParse(value) == null) {
                              return 'Nilai tidak valid';
                            }
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Depreciation Section
                _buildSectionHeader(
                  icon: Icons.trending_down_outlined,
                  title: 'Informasi Depresiasi',
                  color: Color(0xFFF59E0B),
                ),
                const SizedBox(height: 16),

                _buildCard(
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _usefulLifeController,
                        label: 'Umur Ekonomis (Tahun)',
                        icon: Icons.access_time_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        helperText: 'Perkiraan masa pakai asset',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Umur ekonomis harus diisi';
                          }
                          final years = int.tryParse(value);
                          if (years == null || years < 1) {
                            return 'Minimal 1 tahun';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      _buildDropdownField<String>(
                        value: _depreciationMethod,
                        label: 'Metode Depresiasi',
                        icon: Icons.calculate_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        items: const [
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
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Location & Outlet Section
                _buildSectionHeader(
                  icon: Icons.location_on_outlined,
                  title: 'Lokasi & Outlet',
                  color: Color(0xFF8B5CF6),
                ),
                const SizedBox(height: 16),

                _buildCard(
                  child: Column(
                    children: [
                      _buildDropdownField<int>(
                        value: _selectedOutlet,
                        label: 'Outlet',
                        icon: Icons.store_outlined,
                        isRequired: true,
                        enabled: !isEdit,
                        items:
                            _outlets
                                ?.map(
                                  (entry) => DropdownMenuItem(
                                    value: entry.id,
                                    child: Text(entry.outletName),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() {
                              _selectedOutlet = value;
                              _selectedPaymentAccount = null;
                            });
                            fetchPaymentAccounts();
                          }
                        },
                        validator: (value) {
                          if (value == null) {
                            return 'Outlet harus dipilih';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // Payment Account (only show if funding source is cash)
                      if (_fundingSource == 'cash') ...[
                        _buildDropdownField<int>(
                          value: _selectedPaymentAccount ?? 1,
                          label: 'Akun Pembayaran (Cash)',
                          icon: Icons.account_balance_outlined,
                          isRequired: true,
                          enabled: !isEdit,
                          helperText: 'Pilih akun kas untuk pembayaran asset',
                          isLoading: _isLoadingPaymentAccounts,
                          items:
                              _paymentAccounts?.map((account) {
                                return DropdownMenuItem(
                                  value: account.id,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        "${account.accountName} (Rp ${shortFormatter(account.currentBalance)})",
                                        style: TextStyle(
                                          fontWeight: FontWeight.w500,
                                          color: Colors.grey[800],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _selectedPaymentAccount = value);
                            }
                          },
                          validator: (value) {
                            if (_fundingSource == 'cash' && value == null) {
                              return 'Akun pembayaran harus dipilih';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                      ],

                      _buildTextField(
                        controller: _locationController,
                        label: 'Lokasi Deskripsi',
                        icon: Icons.place_outlined,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Supplier & Purchase Section
                _buildSectionHeader(
                  icon: Icons.business_outlined,
                  title: 'Informasi Pembelian',
                  color: Color(0xFFEF4444),
                ),
                const SizedBox(height: 16),

                _buildCard(
                  child: Column(
                    children: [
                      _buildTextField(
                        controller: _supplierController,
                        label: 'Nama Supplier',
                        icon: Icons.local_shipping_outlined,
                      ),
                      const SizedBox(height: 16),

                      _buildTextField(
                        controller: _invoiceController,
                        label: 'Nomor Invoice',
                        icon: Icons.receipt_long_outlined,
                      ),
                      const SizedBox(height: 16),

                      _buildDateField(
                        label: 'Garansi Sampai',
                        icon: Icons.verified_user_outlined,
                        date: _warrantyEndDate,
                        onTap: () => _selectDate(context, true),
                        placeholder: 'Pilih tanggal (opsional)',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Description Section
                _buildSectionHeader(
                  icon: Icons.description_outlined,
                  title: 'Deskripsi Tambahan',
                  color: Color(0xFF6366F1),
                ),
                const SizedBox(height: 16),

                _buildCard(
                  child: _buildTextField(
                    controller: _descriptionController,
                    label: 'Deskripsi',
                    icon: Icons.notes_outlined,
                    maxLines: 4,
                    helperText: 'Catatan atau informasi tambahan tentang asset',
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
                    onPressed: controller.isLoading ? null : _submit,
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
                                Icon(
                                  isEdit
                                      ? Icons.save_outlined
                                      : Icons.add_circle_outline,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  isEdit ? 'Update Asset' : 'Simpan Asset',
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

  Widget _buildCard({required Widget child}) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isRequired = false,
    bool enabled = true,
    String? prefixText,
    String? helperText,
    int maxLines = 1,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label + (isRequired ? ' *' : ''),
        labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14),
        helperText: helperText,
        helperStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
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
        filled: !enabled,
        fillColor: enabled ? Colors.white : Colors.grey[100],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      maxLines: maxLines,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      enabled: enabled,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[800],
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required T value,
    required String label,
    required IconData icon,
    required List<DropdownMenuItem<T>>? items,
    required void Function(T?) onChanged,
    bool isRequired = false,
    bool enabled = true,
    bool isLoading = false,
    String? helperText,
    String? Function(T?)? validator,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      decoration: InputDecoration(
        labelText: label + (isRequired ? ' *' : ''),
        labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14),
        helperText: helperText,
        helperStyle: TextStyle(fontSize: 12, color: Colors.grey[600]),
        prefixIcon: Icon(icon, color: primaryCyan, size: 22),
        suffixIcon:
            isLoading
                ? Padding(
                  padding: EdgeInsets.all(12.0),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: primaryCyan,
                    ),
                  ),
                )
                : null,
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
        filled: !enabled,
        fillColor: enabled ? Colors.white : Colors.grey[100],
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      items: items,
      onChanged: enabled ? onChanged : null,
      validator: validator,
      style: TextStyle(
        fontSize: 14,
        color: Colors.grey[800],
        fontWeight: FontWeight.w500,
      ),
      dropdownColor: Colors.white,
      icon: Icon(Icons.arrow_drop_down, color: primaryCyan),
    );
  }

  Widget _buildDateField({
    required String label,
    required IconData icon,
    required DateTime? date,
    required VoidCallback onTap,
    bool isRequired = false,
    bool enabled = true,
    String? placeholder,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label + (isRequired ? ' *' : ''),
          labelStyle: TextStyle(color: Colors.grey[700], fontSize: 14),
          prefixIcon: Icon(icon, color: primaryCyan, size: 22),
          suffixIcon: Icon(Icons.calendar_today, color: primaryCyan, size: 20),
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
          filled: !enabled,
          fillColor: enabled ? Colors.white : Colors.grey[100],
          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        ),
        child: Text(
          date != null
              ? DateFormat('dd MMMM yyyy').format(date)
              : (placeholder ?? 'Pilih tanggal'),
          style: TextStyle(
            fontSize: 14,
            color: date != null ? Colors.grey[800] : Colors.grey[500],
            fontWeight: date != null ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
