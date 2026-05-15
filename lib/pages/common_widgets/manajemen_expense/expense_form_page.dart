import 'dart:io';
import 'dart:convert';
import 'dart:typed_data'; // ✅ Import untuk Uint8List
import 'package:flutter/foundation.dart'; // ✅ Import untuk kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pos/controller/expense_controller.dart';
import 'package:pos/models/Expense.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

class ExpenseFormPage extends StatefulWidget {
  final Expense? expense;

  const ExpenseFormPage({Key? key, this.expense}) : super(key: key);

  @override
  State<ExpenseFormPage> createState() => _ExpenseFormPageState();
}

class _ExpenseFormPageState extends State<ExpenseFormPage> {
  final _formKey = GlobalKey<FormState>();
  late ExpenseController _controller;
  final ImagePicker _picker = ImagePicker();

  // Form fields
  int? _selectedCategoryId;
  DateTime _selectedDate = DateTime.now();
  final _amountController = TextEditingController();
  final _descriptionController = TextEditingController();
  String _selectedPaymentMethod = 'cash';
  final _paymentAccountController = TextEditingController();

  // Image handling
  List<XFile> _selectedImages = [];
  List<String> _existingImageUrls = [];
  bool _isLoadingImages = false;

  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    _isEditMode = widget.expense != null;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller = context.read<ExpenseController>();
      if (_controller.categories.isEmpty) {
        _controller.loadCategories();
      }

      if (_isEditMode) {
        _loadExpenseData();
      }
    });
  }

  void _loadExpenseData() {
    final expense = widget.expense!;
    setState(() {
      _selectedCategoryId = expense.expenseCategoryId;
      _selectedDate = DateTime.parse(expense.expenseDate);
      _amountController.text = expense.amount.toStringAsFixed(0);
      _descriptionController.text = expense.description ?? '';
      _selectedPaymentMethod = expense.paymentMethod;
      _paymentAccountController.text = expense.paymentAccount ?? '';
      _existingImageUrls = expense.receiptImages ?? [];
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _descriptionController.dispose();
    _paymentAccountController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    try {
      final List<XFile> images = await _picker.pickMultiImage(
        imageQuality: 70,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (images.isNotEmpty) {
        // Limit to 5 images total
        int remainingSlots =
            5 - _selectedImages.length - _existingImageUrls.length;
        if (images.length > remainingSlots) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Maksimal 5 foto. Anda hanya bisa menambah $remainingSlots foto lagi.',
              ),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        setState(() {
          _selectedImages.addAll(images);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memilih gambar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _captureImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (image != null) {
        if (_selectedImages.length + _existingImageUrls.length >= 5) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Maksimal 5 foto'),
              backgroundColor: Colors.orange,
            ),
          );
          return;
        }

        setState(() {
          _selectedImages.add(image);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengambil foto: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeNewImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _removeExistingImage(int index) {
    setState(() {
      _existingImageUrls.removeAt(index);
    });
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Container(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ✅ Hide camera option on web
                if (!kIsWeb)
                  ListTile(
                    leading: Icon(Icons.camera_alt, color: Color(0xFF00BCD4)),
                    title: Text('Ambil Foto'),
                    onTap: () {
                      Navigator.pop(context);
                      _captureImage();
                    },
                  ),
                ListTile(
                  leading: Icon(Icons.photo_library, color: Color(0xFF00BCD4)),
                  title: Text('Pilih dari Galeri'),
                  onTap: () {
                    Navigator.pop(context);
                    _pickImages();
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<List<String>> _convertImagesToBase64() async {
    List<String> base64Images = [];

    for (var image in _selectedImages) {
      try {
        final bytes = await image.readAsBytes();
        final base64String = base64Encode(bytes);
        base64Images.add(base64String);
      } catch (e) {
        print('Error converting image: $e');
      }
    }

    return base64Images;
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate:
          _selectedDate.isAfter(now) ? now : _selectedDate, // ✅ clamp ke now
      firstDate: DateTime(2020),
      lastDate: now,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: Color(0xFF00BCD4),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(foregroundColor: Color(0xFF00BCD4)),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pilih kategori pengeluaran'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isLoadingImages = true;
    });

    // Convert new images to base64
    List<String> newBase64Images = await _convertImagesToBase64();

    // Combine existing URLs with new base64 images
    List<String> allImages = [..._existingImageUrls, ...newBase64Images];

    setState(() {
      _isLoadingImages = false;
    });

    final formData = ExpenseFormData(
      outletId: _controller.currentOutletId,
      expenseCategoryId: _selectedCategoryId!,
      expenseDate: DateFormat('yyyy-MM-dd').format(_selectedDate),
      amount: double.parse(_amountController.text.replaceAll('.', '')),
      description:
          _descriptionController.text.isEmpty
              ? null
              : _descriptionController.text,
      paymentMethod: _selectedPaymentMethod,
      paymentAccount:
          _paymentAccountController.text.isEmpty
              ? null
              : _paymentAccountController.text,
      receiptImages: allImages.isEmpty ? null : allImages,
    );

    bool success;
    if (_isEditMode) {
      success = await _controller.updateExpense(widget.expense!.id, formData);
    } else {
      success = await _controller.createExpense(formData);
    }

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditMode
                ? 'Pengeluaran berhasil diupdate'
                : 'Pengeluaran berhasil ditambahkan',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_outline_rounded, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(child: Text(_getFriendlyError(_controller.error ?? ''))),
            ],
          ),
          backgroundColor: Colors.red[700],
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: Text(
          _isEditMode ? 'Edit Pengeluaran' : 'Tambah Pengeluaran',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: Color(0xFF00BCD4),
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Consumer<ExpenseController>(
        builder: (context, controller, child) {
          if (controller.isLoading && _isEditMode) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Color(0xFF00BCD4)),
                  SizedBox(height: 16),
                  Text(
                    'Memuat data...',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info Card
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.cyan,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Color(0xFF00BCD4).withOpacity(0.3),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.receipt_long,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isEditMode
                                    ? 'Edit Data Pengeluaran'
                                    : 'Form Pengeluaran Baru',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Lengkapi formulir di bawah ini',
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 24),

                  // Category Dropdown
                  _buildSectionLabel('Kategori Pengeluaran', Icons.category),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: DropdownButtonFormField<int>(
                      value: _selectedCategoryId,
                      decoration: InputDecoration(
                        hintText: 'Pilih kategori',
                        prefixIcon: Icon(
                          Icons.list_alt,
                          color: Color(0xFF00BCD4),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                      items:
                          controller.categories.map((category) {
                            return DropdownMenuItem(
                              value: category.id,
                              child: Text(category.name),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCategoryId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) return 'Kategori harus dipilih';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Date Picker
                  _buildSectionLabel(
                    'Tanggal Pengeluaran',
                    Icons.calendar_today,
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _selectDate,
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Color(0xFF00BCD4).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.event,
                              color: Color(0xFF00BCD4),
                              size: 20,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              DateFormat(
                                'dd MMMM yyyy',
                                'id_ID',
                              ).format(_selectedDate),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_drop_down, color: Colors.grey[600]),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Amount
                  _buildSectionLabel('Jumlah Pengeluaran', Icons.payments),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        _ThousandsSeparatorInputFormatter(),
                      ],
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        prefixIcon: Container(
                          padding: EdgeInsets.all(12),
                          child: Text(
                            'Rp',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFEF4444),
                            ),
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 20,
                        ),
                      ),
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFEF4444),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Jumlah harus diisi';
                        final amount = double.tryParse(
                          value.replaceAll('.', ''),
                        );
                        if (amount == null || amount <= 0)
                          return 'Jumlah tidak valid';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Description
                  _buildSectionLabel('Keterangan', Icons.description),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: TextFormField(
                      controller: _descriptionController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Tulis keterangan pengeluaran',
                        hintStyle: TextStyle(color: Colors.grey[400]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: EdgeInsets.all(16),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty)
                          return 'Deskripsi harus diisi';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Upload Images Section
                  _buildSectionLabel(
                    'Bukti Nota / Struk (Opsional)',
                    Icons.camera_alt,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Upload Button
                        InkWell(
                          onTap:
                              (_selectedImages.length +
                                          _existingImageUrls.length <
                                      5)
                                  ? _showImageOptions
                                  : null,
                          child: Container(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            decoration: BoxDecoration(
                              color:
                                  (_selectedImages.length +
                                              _existingImageUrls.length <
                                          5)
                                      ? Color(0xFF00BCD4).withOpacity(0.1)
                                      : Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color:
                                    (_selectedImages.length +
                                                _existingImageUrls.length <
                                            5)
                                        ? Color(0xFF00BCD4)
                                        : Colors.grey[400]!,
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate,
                                  color:
                                      (_selectedImages.length +
                                                  _existingImageUrls.length <
                                              5)
                                          ? Color(0xFF00BCD4)
                                          : Colors.grey[600],
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Tambah Foto (Maks. 5)',
                                  style: TextStyle(
                                    color:
                                        (_selectedImages.length +
                                                    _existingImageUrls.length <
                                                5)
                                            ? Color(0xFF00BCD4)
                                            : Colors.grey[600],
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Display selected images
                        if (_existingImageUrls.isNotEmpty ||
                            _selectedImages.isNotEmpty) ...[
                          SizedBox(height: 12),
                          Text(
                            '${_existingImageUrls.length + _selectedImages.length} foto dipilih',
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              // Existing images
                              ..._existingImageUrls.asMap().entries.map((
                                entry,
                              ) {
                                return _buildImageThumbnail(
                                  imageUrl: entry.value,
                                  onRemove:
                                      () => _removeExistingImage(entry.key),
                                );
                              }).toList(),
                              // New images
                              ..._selectedImages.asMap().entries.map((entry) {
                                return _buildImageThumbnail(
                                  xFile: entry.value,
                                  onRemove: () => _removeNewImage(entry.key),
                                );
                              }).toList(),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Submit Button
                  Container(
                    width: double.infinity,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.cyan,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ElevatedButton(
                      onPressed:
                          (controller.isLoading || _isLoadingImages)
                              ? null
                              : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child:
                          (controller.isLoading || _isLoadingImages)
                              ? SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                              : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isEditMode ? Icons.update : Icons.save,
                                    color: Colors.white,
                                    size: 22,
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    _isEditMode
                                        ? 'Update Pengeluaran'
                                        : 'Simpan Pengeluaran',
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
                  SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSectionLabel(String label, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Color(0xFF00BCD4)),
        SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
            color: Colors.grey[800],
          ),
        ),
      ],
    );
  }

  // ✅ WIDGET BARU: Support Web & Mobile
  Widget _buildImageThumbnail({
    XFile? xFile,
    String? imageUrl,
    required VoidCallback onRemove,
  }) {
    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: _buildImageWidget(xFile: xFile, imageUrl: imageUrl),
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: IconButton(
            icon: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.close, size: 16, color: Colors.white),
            ),
            onPressed: onRemove,
          ),
        ),
      ],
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
                color: Color(0xFF00BCD4),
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

  String _getFriendlyError(String error) {
    if (error.contains('SocketException') ||
        error.contains('Failed host lookup') ||
        error.contains('ClientException')) {
      return 'Tidak ada koneksi internet. Periksa jaringan Anda.';
    }
    if (error.contains('timeout') || error.contains('TimeoutException')) {
      return 'Koneksi timeout. Coba lagi beberapa saat.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }
}

class _ThousandsSeparatorInputFormatter extends TextInputFormatter {
  final NumberFormat _formatter = NumberFormat('#,###', 'id_ID');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.isEmpty) return newValue;

    final int value = int.tryParse(newValue.text.replaceAll('.', '')) ?? 0;
    final String newText = _formatter.format(value).replaceAll(',', '.');

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
    );
  }
}
