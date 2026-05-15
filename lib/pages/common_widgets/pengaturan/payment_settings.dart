import 'dart:io';
import 'dart:convert'; // ✅ Import untuk base64Encode
import 'dart:typed_data'; // ✅ Import untuk Uint8List
import 'package:flutter/foundation.dart'; // ✅ Import untuk kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pos/models/PaymentMethod.dart';
import 'package:pos/services/payment_method_services.dart';

class PaymentSettingsPage extends StatefulWidget {
  const PaymentSettingsPage({super.key});

  @override
  State<PaymentSettingsPage> createState() => _PaymentSettingsPageState();
}

class _PaymentSettingsPageState extends State<PaymentSettingsPage> {
  final PaymentMethodService _service = PaymentMethodService();

  List<PaymentMethod> paymentMethods = [];
  bool loading = true;

  String? _errorMessage;

  static const Color primaryCyan = Color(0xFF00BCD4);
  static const Color primaryBlue = Color(0xFF3B82F6);

  @override
  void initState() {
    super.initState();
    _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    setState(() {
      loading = true;
      _errorMessage = null; // ✅ clear error
    });
    try {
      final methods = await _service.getAllPaymentMethods();
      setState(() {
        paymentMethods = methods;
        loading = false;
      });
    } catch (e) {
      setState(() {
        loading = false;
        _errorMessage = e.toString(); // ✅ simpan error
      });
    }
  }

  // Group payment methods by type
  Map<String, List<PaymentMethod>> _groupByType() {
    Map<String, List<PaymentMethod>> grouped = {
      'bank_transfer': [],
      'qris': [],
      'cash': [],
      'credit': [],
      'open_nota': [],
    };

    for (var method in paymentMethods) {
      if (method.type == 'bank_transfer') {
        grouped['bank_transfer']!.add(method);
      } else if (method.type == 'qris_static' ||
          method.type == 'qris_dynamic') {
        grouped['qris']!.add(method);
      } else if (method.type == 'cash') {
        grouped['cash']!.add(method);
      } else if (method.type == 'credit') {
        grouped['credit']!.add(method);
      } else if (method.type == 'open_nota') {
        grouped['open_nota']!.add(method);
      }
    }

    return grouped;
  }

  Future<void> _toggleActive(PaymentMethod method) async {
    try {
      final result = await _service.togglePaymentMethod(
        method.id!,
        !method.isActive,
      );
      if (result) {
        _loadPaymentMethods();
        _showSuccessSnackBar(
          method.isActive
              ? '${method.name} dinonaktifkan'
              : '${method.name} diaktifkan',
        );
      } else {
        _showErrorSnackBar('${method.name} tidak bisa diaktifkan.');
      }
    } catch (e) {
      _showErrorSnackBar('Gagal mengubah status: $e');
    }
  }

  Future<void> _deleteMethod(PaymentMethod method) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text('Hapus Metode Pembayaran'),
            content: Text('Yakin ingin menghapus "${method.name}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                child: const Text('Hapus'),
              ),
            ],
          ),
    );

    if (confirm == true) {
      try {
        await _service.deletePaymentMethod(method.id!);
        _loadPaymentMethods();
        _showSuccessSnackBar('${method.name} berhasil dihapus');
      } catch (e) {
        _showErrorSnackBar('Gagal menghapus: $e');
      }
    }
  }

  void _showAddEditDialog({PaymentMethod? method, required String type}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => _PaymentMethodForm(
            service: _service,
            method: method,
            type: type,
            onSaved: () {
              Navigator.pop(context);
              _loadPaymentMethods();
              _showSuccessSnackBar(
                method == null
                    ? 'Metode pembayaran berhasil ditambahkan'
                    : 'Metode pembayaran berhasil diupdate',
              );
            },
          ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final grouped = _groupByType();

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        title: Text(
          'Pengaturan Pembayaran',
          style: TextStyle(
            color: Colors.grey[800],
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(color: Colors.grey[800]),
      ),
      body:
          loading
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const CircularProgressIndicator(color: primaryCyan),
                    const SizedBox(height: 16),
                    Text(
                      'Memuat metode pembayaran...',
                      style: TextStyle(color: Colors.grey[600], fontSize: 14),
                    ),
                  ],
                ),
              )
              : _errorMessage != null
              ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.08),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _errorMessage!.contains('SocketException') ||
                                  _errorMessage!.contains(
                                    'Failed host lookup',
                                  ) ||
                                  _errorMessage!.contains('ClientException')
                              ? Icons.wifi_off_rounded
                              : Icons.cloud_off_rounded,
                          size: 56,
                          color: Colors.orange,
                        ),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        _errorMessage!.contains('SocketException') ||
                                _errorMessage!.contains('Failed host lookup') ||
                                _errorMessage!.contains('ClientException')
                            ? 'Tidak Ada Koneksi'
                            : 'Gagal Memuat Data',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Periksa koneksi internet Anda, lalu coba lagi.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _loadPaymentMethods,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Coba Lagi'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryCyan,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
              : RefreshIndicator(
                onRefresh: _loadPaymentMethods,
                color: primaryCyan,
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),

                      // SECTION 1: Bank Transfer
                      _buildSectionHeader(
                        'Transfer Bank',
                        Icons.account_balance,
                        primaryBlue,
                        onAdd: () => _showAddEditDialog(type: 'bank_transfer'),
                      ),
                      if (grouped['bank_transfer']!.isEmpty)
                        _buildEmptyState('Belum ada bank yang ditambahkan')
                      else
                        ...grouped['bank_transfer']!.map(
                          (method) => _buildPaymentMethodCard(method),
                        ),

                      const SizedBox(height: 24),

                      // SECTION 2: QRIS
                      _buildSectionHeader(
                        'QRIS',
                        Icons.qr_code_2,
                        primaryCyan,
                        onAdd: () => _showQrisTypeDialog(),
                      ),
                      if (grouped['qris']!.isEmpty)
                        _buildEmptyState('Belum ada QRIS yang ditambahkan')
                      else
                        ...grouped['qris']!.map(
                          (method) => _buildPaymentMethodCard(method),
                        ),

                      const SizedBox(height: 24),

                      // SECTION 3: Cash
                      _buildSectionHeader(
                        'Tunai',
                        Icons.money,
                        Colors.green,
                        showAddButton: false,
                      ),
                      if (grouped['cash']!.isEmpty)
                        _buildCashDefaultButton()
                      else
                        ...grouped['cash']!.map(
                          (method) => _buildPaymentMethodCard(method),
                        ),

                      const SizedBox(height: 24),

                      // SECTION 4: Kredit
                      _buildSectionHeader(
                        'Kredit',
                        Icons.payment,
                        Colors.yellow.shade700,
                        showAddButton: false,
                      ),
                      if (grouped['credit']!.isEmpty)
                        _buildEmptyState("Tidak ada pembayaran credit")
                      else
                        ...grouped['credit']!.map(
                          (method) => _buildPaymentMethodCard(method),
                        ),

                      const SizedBox(height: 24),

                      // SECTION 5: Open Nota
                      _buildSectionHeader(
                        'Open Nota',
                        Icons.note_alt,
                        Colors.green.shade700,
                        showAddButton: false,
                      ),
                      if (grouped['open_nota']!.isEmpty)
                        _buildEmptyState("Tidak ada Open Nota")
                      else
                        ...grouped['open_nota']!.map(
                          (method) => _buildPaymentMethodCard(method),
                        ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildSectionHeader(
    String title,
    IconData icon,
    Color color, {
    VoidCallback? onAdd,
    bool showAddButton = true,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
          const Spacer(),
          if (showAddButton && onAdd != null)
            TextButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Tambah'),
              style: TextButton.styleFrom(
                foregroundColor: color,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPaymentMethodCard(PaymentMethod method) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color:
                method.isActive
                    ? primaryCyan.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            _getIconData(method.getIconName()),
            color: method.isActive ? primaryCyan : Colors.grey,
            size: 24,
          ),
        ),
        title: Text(
          method.name,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: method.isActive ? Colors.black87 : Colors.grey,
          ),
        ),
        subtitle: Text(
          method.getSubtitle(),
          style: TextStyle(fontSize: 13, color: Colors.grey[600]),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Switch(
              value: method.isActive,
              onChanged: (_) => _toggleActive(method),
              activeColor: primaryCyan,
            ),
            PopupMenuButton(
              icon: Icon(Icons.more_vert, color: Colors.grey[600]),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              itemBuilder:
                  (context) => [
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.edit, size: 20, color: Colors.blue),
                          SizedBox(width: 12),
                          Text('Edit'),
                        ],
                      ),
                      onTap: () {
                        Future.delayed(
                          Duration.zero,
                          () => _showAddEditDialog(
                            method: method,
                            type: method.type,
                          ),
                        );
                      },
                    ),
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 12),
                          Text('Hapus'),
                        ],
                      ),
                      onTap: () {
                        Future.delayed(
                          Duration.zero,
                          () => _deleteMethod(method),
                        );
                      },
                    ),
                  ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(String message) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Center(
        child: Text(
          message,
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
      ),
    );
  }

  Widget _buildCashDefaultButton() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ElevatedButton.icon(
        onPressed: () async {
          try {
            await _service.createPaymentMethod(
              PaymentMethod(type: 'cash', name: 'Tunai', isActive: true),
              null,
            );
            _loadPaymentMethods();
            _showSuccessSnackBar('Pembayaran tunai diaktifkan');
          } catch (e) {
            _showErrorSnackBar('Gagal menambahkan: $e');
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Aktifkan Pembayaran Tunai'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  void _showQrisTypeDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            title: const Text('Pilih Jenis QRIS'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.qr_code_2, color: primaryCyan),
                  title: const Text('QRIS Static'),
                  subtitle: const Text('QR code tetap'),
                  onTap: () {
                    Navigator.pop(context);
                    _showAddEditDialog(type: 'qris_static');
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(
                    Icons.qr_code_scanner,
                    color: Colors.green,
                  ),
                  title: const Text('QRIS Dynamic'),
                  subtitle: const Text('Via Midtrans'),
                  onTap: () {
                    Navigator.pop(context);
                    _showAddEditDialog(type: 'qris_dynamic');
                  },
                ),
              ],
            ),
          ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'qr_code':
        return Icons.qr_code_2;
      case 'account_balance':
        return Icons.account_balance;
      case 'money':
        return Icons.money;
      default:
        return Icons.payment;
    }
  }
}

// ============================================================
// FORM DIALOG untuk Add/Edit Payment Method
// ✅ DENGAN MULTI-PLATFORM SUPPORT
// ============================================================

class _PaymentMethodForm extends StatefulWidget {
  final PaymentMethodService service;
  final PaymentMethod? method; // null = create, not null = edit
  final String type;
  final VoidCallback onSaved;

  const _PaymentMethodForm({
    required this.service,
    required this.type,
    required this.onSaved,
    this.method,
  });

  @override
  State<_PaymentMethodForm> createState() => _PaymentMethodFormState();
}

class _PaymentMethodFormState extends State<_PaymentMethodForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _bankNameController;
  late TextEditingController _accountNumberController;
  late TextEditingController _accountNameController;

  // ✅ Support multi-platform
  XFile? _qrImageXFile; // Untuk menyimpan XFile
  String? _existingQrImageUrl; // Untuk existing image dari server
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.method?.name ?? '');
    _bankNameController = TextEditingController(
      text: widget.method?.bankName ?? '',
    );
    _accountNumberController = TextEditingController(
      text: widget.method?.accountNumber ?? '',
    );
    _accountNameController = TextEditingController(
      text: widget.method?.accountName ?? '',
    );

    // ✅ Load existing image URL jika edit mode
    _existingQrImageUrl = widget.method?.qrImage;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountNameController.dispose();
    super.dispose();
  }

  // ✅ UPDATED: Pilih gambar dengan support multi-platform
  Future<void> _pickQrImage() async {
    final picker = ImagePicker();

    // Tampilkan pilihan sumber gambar
    if (!kIsWeb) {
      // Di mobile, tampilkan opsi camera atau gallery
      await showModalBottomSheet(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        builder:
            (context) => Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(
                      Icons.camera_alt,
                      color: Color(0xFF00BCD4),
                    ),
                    title: const Text('Ambil Foto'),
                    onTap: () async {
                      Navigator.pop(context);
                      final picked = await picker.pickImage(
                        source: ImageSource.camera,
                        imageQuality: 80,
                      );
                      if (picked != null) {
                        setState(() {
                          _qrImageXFile = picked;
                          _existingQrImageUrl = null; // Clear existing URL
                        });
                      }
                    },
                  ),
                  ListTile(
                    leading: const Icon(
                      Icons.photo_library,
                      color: Color(0xFF00BCD4),
                    ),
                    title: const Text('Pilih dari Galeri'),
                    onTap: () async {
                      Navigator.pop(context);
                      final picked = await picker.pickImage(
                        source: ImageSource.gallery,
                        imageQuality: 80,
                      );
                      if (picked != null) {
                        setState(() {
                          _qrImageXFile = picked;
                          _existingQrImageUrl = null; // Clear existing URL
                        });
                      }
                    },
                  ),
                ],
              ),
            ),
      );
    } else {
      // Di web, langsung pick dari gallery
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );
      if (picked != null) {
        setState(() {
          _qrImageXFile = picked;
          _existingQrImageUrl = null; // Clear existing URL
        });
      }
    }
  }

  // ✅ UPDATED: Convert XFile to File atau Base64
  Future<dynamic> _prepareImageForUpload() async {
    if (_qrImageXFile == null) return null;

    if (kIsWeb) {
      // ✅ WEB: Convert to base64
      try {
        final bytes = await _qrImageXFile!.readAsBytes();
        return base64Encode(bytes);
      } catch (e) {
        print('Error converting image to base64: $e');
        return null;
      }
    } else {
      // ✅ MOBILE: Return File object
      return File(_qrImageXFile!.path);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // ✅ Prepare image data (File untuk mobile, base64 untuk web)
      final imageData = await _prepareImageForUpload();

      final method = PaymentMethod(
        id: widget.method?.id,
        type: widget.type,
        name: _nameController.text.trim(),
        bankName:
            widget.type == 'bank_transfer'
                ? _bankNameController.text.trim()
                : null,
        accountNumber:
            widget.type == 'bank_transfer'
                ? _accountNumberController.text.trim()
                : null,
        accountName:
            widget.type == 'bank_transfer'
                ? _accountNameController.text.trim()
                : null,
        qrImage: _existingQrImageUrl, // Keep existing URL if not changed
        isActive: widget.method?.isActive ?? true,
      );

      if (widget.method == null) {
        // Create
        await widget.service.createPaymentMethod(method, imageData);
      } else {
        // Update
        await widget.service.updatePaymentMethod(
          widget.method!.id!,
          method,
          imageData,
        );
      }

      widget.onSaved();
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Text(
                      widget.method == null ? 'Tambah Metode' : 'Edit Metode',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Nama Metode
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Metode',
                    hintText: 'Contoh: BCA Transfer, BNI Transfer',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.label),
                  ),
                  validator:
                      (v) =>
                          v?.trim().isEmpty == true ? 'Nama harus diisi' : null,
                ),
                const SizedBox(height: 16),

                // Form Bank Transfer
                if (widget.type == 'bank_transfer') ...[
                  TextFormField(
                    controller: _bankNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Bank',
                      hintText: 'Contoh: BCA, Mandiri',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.account_balance),
                    ),
                    validator:
                        (v) =>
                            v?.trim().isEmpty == true
                                ? 'Nama bank harus diisi'
                                : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _accountNumberController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Nomor Rekening',
                      hintText: '1234567890',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.credit_card),
                    ),
                    validator:
                        (v) =>
                            v?.trim().isEmpty == true
                                ? 'Nomor rekening harus diisi'
                                : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _accountNameController,
                    decoration: const InputDecoration(
                      labelText: 'Atas Nama',
                      hintText: 'PT Toko Sejahtera',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator:
                        (v) =>
                            v?.trim().isEmpty == true
                                ? 'Nama pemilik rekening harus diisi'
                                : null,
                  ),
                ],

                // Form QRIS Static
                if (widget.type == 'qris_static') ...[
                  const Text(
                    'Upload QR Code',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _pickQrImage,
                    child: Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      child: _buildQrPreview(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _pickQrImage,
                    icon: const Icon(Icons.upload_file),
                    label: Text(kIsWeb ? 'Pilih Gambar' : 'Pilih/Ambil Gambar'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF00BCD4),
                    ),
                    child:
                        _isLoading
                            ? const CircularProgressIndicator(
                              color: Colors.white,
                            )
                            : Text(
                              widget.method == null ? 'Tambah' : 'Simpan',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ✅ UPDATED: Build QR preview dengan multi-platform support
  Widget _buildQrPreview() {
    // Jika ada gambar baru yang dipilih
    if (_qrImageXFile != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _buildImageWidget(xFile: _qrImageXFile),
      );
    }

    // Jika ada existing image dari server
    if (_existingQrImageUrl != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: _buildImageWidget(imageUrl: _existingQrImageUrl),
      );
    }

    // Placeholder jika belum ada gambar
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.qr_code_2, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 12),
          Text(
            'Tap untuk upload QR code',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  // ✅ HELPER: Build image widget berdasarkan platform
  Widget _buildImageWidget({XFile? xFile, String? imageUrl}) {
    // Jika ada imageUrl (existing image dari server)
    if (imageUrl != null) {
      return Image.network(imageUrl, fit: BoxFit.cover);
    }

    // Jika ada xFile (new image)
    if (xFile != null) {
      if (kIsWeb) {
        // ✅ WEB: Gunakan FutureBuilder dengan Image.memory
        return FutureBuilder<Uint8List>(
          future: xFile.readAsBytes(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done &&
                snapshot.hasData) {
              return Image.memory(snapshot.data!, fit: BoxFit.cover);
            }
            return Center(
              child: CircularProgressIndicator(
                color: const Color(0xFF00BCD4),
                strokeWidth: 2,
              ),
            );
          },
        );
      } else {
        // ✅ MOBILE: Gunakan Image.file
        return Image.file(File(xFile.path), fit: BoxFit.cover);
      }
    }

    // Fallback: placeholder
    return Container(
      color: Colors.grey[300],
      child: Icon(Icons.image, color: Colors.grey[600]),
    );
  }
}
